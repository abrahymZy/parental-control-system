import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:final_project/service/dbhelber.dart';
import 'package:sqflite/sqflite.dart';

class SyncService {
  static const String baseUrl = 'http://projectschool.runasp.net/api';
  static const String checkConnectionUrl =
      'http://projectschool.runasp.net/api/Connect/ConnectToDB';

  static Timer? _syncTimer;
  static bool _isSyncing = false;
  static bool isFirst = false;

  // تشغيل المزامنة الدورية كل دقيقة
  static void startPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (timer) async {
      if (_isSyncing) return;
      _isSyncing = true;
      try {
        debugPrint("Periodic sync started at ${DateTime.now()}");
        await syncAll();
      } catch (e) {
        debugPrint("Periodic sync failed: $e");
      } finally {
        _isSyncing = false;
      }
    });
  }

  // التحقق من الاتصال بالإنترنت + السيرفر
  static Future<bool> isConnected() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();

      bool hasInternet = connectivityResult.any(
        (result) =>
            result == ConnectivityResult.mobile ||
            result == ConnectivityResult.wifi ||
            result == ConnectivityResult.ethernet,
      );

      if (!hasInternet) return false;

      final response = await http
          .get(Uri.parse(checkConnectionUrl))
          .timeout(Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> postData(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
          .timeout(Duration(seconds: 15));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint("Error posting to $endpoint: $e");
      return false;
    }
  }

  static Future<void> _safeSync(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      debugPrint("Sync error: $e");
    }
  }

  static Future<void> syncAll({
    void Function(double progress, String status)? onProgress,
  }) async {
    if (onProgress != null) {
      onProgress(0.0, "جاري التحقق من الاتصال بالخادم...");
    }
    if (!await isConnected()) {
      debugPrint("No internet/server connection. Skipping sync.");
      if (onProgress != null) {
        onProgress(-1.0, "لا يوجد اتصال بالإنترنت أو بالخادم");
      }
      return;
    }

    debugPrint("Internet connected. Starting synchronization...");
    // bool isFirst = await User.isEmpty();

    final steps = [
      ("مزامنة بيانات المستخدمين...", syncUsersSafe),
      ("مزامنة بيانات المعلمين...", syncTeachersSafe),
      ("مزامنة درجات الطلاب...", syncDegreesSafe),
      ("مزامنة الصفوف الدراسية...", syncClassesSafe),
      ("مزامنة بيانات الطلاب...", syncStudentsSafe),
      ("مزامنة المواد الدراسية...", syncSubjectsSafe),
      ("مزامنة المحاضرات...", syncLecturesSafe),
      ("مزامنة الدروس التعليمية...", syncLessonsSafe),
      ("مزامنة الواجبات المدرسية...", syncHomeworkSafe),
      ("مزامنة الرسائل والدردشات...", syncMessagesSafe),
    ];

    for (int i = 0; i < steps.length; i++) {
      final stepName = steps[i].$1;
      final stepFn = steps[i].$2;

      if (onProgress != null) {
        onProgress(i / steps.length, stepName);
      }

      await _safeSync(stepFn);
    }

    if (isFirst) {
      if (onProgress != null) {
        onProgress(0.95, "تهيئة بيانات المستخدمين الأولى...");
      }
      List<Map<String, Object?>> stu = await Dbhelber.db!.rawQuery(
        """SELECT Students.*, Class_name
         FROM  Classes, Students
         WHERE Students.Class_id = Classes.Class_id""",
      );

      var batch = Dbhelber.db!.batch();

      for (Map<dynamic, dynamic> s in stu) {
        batch.insert("user", {
          "user_id": "s_${s["Stu_id"]}",
          "user_name": s["Stu_name"],
          "state": s["state"],
          "password": s["phone"],
        });
      }

      List<Map<String, Object?>> teach = await Dbhelber.db!.query("Teachers");
      for (Map<dynamic, dynamic> th in teach) {
        batch.insert("user", {
          "user_id": "t_${th["Teach_id"]}",
          "user_name": th["Teach_name"],
          "state": th["state"],
          "password": th["phone"],
        });
      }

      await batch.commit(noResult: true);
      isFirst = false;
    }

    if (onProgress != null) {
      onProgress(1.0, "اكتملت مزامنة البيانات بنجاح!");
    }

    debugPrint("Synchronization completed successfully.");
  }

  static Future<void> syncUsersSafe() async {
    Database db = await Dbhelber.createDataBaase();
    final response = await http
        .get(Uri.parse('$baseUrl/Users/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = json.decode(response.body);
      final localData = await db.query('user');
      Map localMap = {
        for (var item in localData) item['user_id'].toString(): item,
      };

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        String apiId = apiItem['user_id'].toString();
        var localItem = localMap[apiId];
        int apiState = apiItem['state'] == true ? 1 : 0;

        if (localItem == null) {
          batch.insert('user', {
            'user_id': apiId,
            'user_name': apiItem['user_name'],
            'password': apiItem['password'],
            'state': apiState,
          });
        } else {
          bool isDifferent =
              localItem['user_name'] != apiItem['user_name'] ||
              localItem['password'] != apiItem['password'] ||
              localItem['state'] != apiState;

          if (isDifferent) {
            batch.update(
              'user',
              {
                'user_name': apiItem['user_name'],
                'password': apiItem['password'],
                'state': apiState,
              },
              where: 'user_id = ?',
              whereArgs: [apiId],
            );
          }
        }
      }

      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncTeachersSafe() async {
    Database db = await Dbhelber.createDataBaase();
    final response = await http
        .get(Uri.parse('$baseUrl/Teacher'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = json.decode(response.body);
      final localData = await db.query('Teachers');
      Map localMap = {for (var item in localData) item['Teach_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['teach_id']];
        int apiState = apiItem['state'] == true ? 1 : 0;

        if (localItem == null) {
          batch.insert('Teachers', {
            'Teach_id': apiItem['teach_id'],
            'Teach_name': apiItem['teach_name'],
            'image': apiItem['image'],
            'state': apiState,
            'phone': apiItem['phone'],
          });
        } else {
          bool isDifferent =
              localItem['Teach_name'] != apiItem['teach_name'] ||
              localItem['image'] != apiItem['image'] ||
              localItem['state'] != apiState ||
              localItem['phone'] != apiItem['phone'];

          if (isDifferent) {
            batch.update(
              'Teachers',
              {
                'Teach_name': apiItem['teach_name'],
                'image': apiItem['image'],
                'state': apiState,
                'phone': apiItem['phone'],
              },
              where: 'Teach_id = ?',
              whereArgs: [apiItem['teach_id']],
            );
          }
        }
      }
      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncClassesSafe() async {
    Database db = await Dbhelber.createDataBaase();
    final response = await http
        .get(Uri.parse('$baseUrl/Classes/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = json.decode(response.body);
      final localData = await db.query('Classes');
      Map localMap = {for (var item in localData) item['Class_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['class_id']];

        if (localItem == null) {
          batch.insert('Classes', {
            'Class_id': apiItem['class_id'],
            'Class_name': apiItem['class_name'],
            'Group_name': apiItem['group_name'],
            'Count_stu': apiItem['count_stu'] ?? 0,
          });
        } else {
          bool isDifferent =
              localItem['Class_name'] != apiItem['class_name'] ||
              localItem['Group_name'] != apiItem['group_name'] ||
              localItem['Count_stu'] != (apiItem['count_stu'] ?? 0);

          if (isDifferent) {
            batch.update(
              'Classes',
              {
                'Class_name': apiItem['class_name'],
                'Group_name': apiItem['group_name'],
                'Count_stu': apiItem['count_stu'] ?? 0,
              },
              where: 'Class_id = ?',
              whereArgs: [apiItem['class_id']],
            );
          }
        }
      }
      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncStudentsSafe() async {
    Database db = await Dbhelber.createDataBaase();
    final response = await http
        .get(Uri.parse('$baseUrl/Student'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = json.decode(response.body);
      final localData = await db.query('Students');
      Map localMap = {for (var item in localData) item['Stu_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['stu_id']];
        int apiState = apiItem['state'] == true ? 1 : 0;

        if (localItem == null) {
          batch.insert('Students', {
            'Stu_id': apiItem['stu_id'],
            'Stu_name': apiItem['stu_name'],
            'Class_id': apiItem['class_id'],
            'Emage': apiItem['image'],
            'state': apiState,
            'phone': apiItem['phone'],
          });
        } else {
          bool isDifferent =
              localItem['Stu_name'] != apiItem['stu_name'] ||
              localItem['Class_id'] != apiItem['class_id'] ||
              localItem['Emage'] != apiItem['image'] ||
              localItem['state'] != apiState ||
              localItem['phone'] != apiItem['phone'];

          if (isDifferent) {
            batch.update(
              'Students',
              {
                'Stu_name': apiItem['stu_name'],
                'Class_id': apiItem['class_id'],
                'Emage': apiItem['image'],
                'state': apiState,
                'phone': apiItem['phone'],
              },
              where: 'Stu_id = ?',
              whereArgs: [apiItem['stu_id']],
            );
          }
        }
      }
      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncSubjectsSafe() async {
    Database db = await Dbhelber.createDataBaase();
    final response = await http
        .get(Uri.parse('$baseUrl/Subject'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = json.decode(response.body);
      final localData = await db.query('Subjects');
      Map localMap = {for (var item in localData) item['Sub_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['sub_id']];

        if (localItem == null) {
          batch.insert('Subjects', {
            'Sub_id': apiItem['sub_id'],
            'Sub_name': apiItem['sub_name'],
            'Class_id': apiItem['class_id'],
          });
        } else {
          bool isDifferent =
              localItem['Sub_name'] != apiItem['sub_name'] ||
              localItem['Class_id'] != apiItem['class_id'];

          if (isDifferent) {
            batch.update(
              'Subjects',
              {
                'Sub_name': apiItem['sub_name'],
                'Class_id': apiItem['class_id'],
              },
              where: 'Sub_id = ?',
              whereArgs: [apiItem['sub_id']],
            );
          }
        }
      }
      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncLecturesSafe() async {
    Database db = await Dbhelber.createDataBaase();

    final response = await http
        .get(Uri.parse('$baseUrl/Lecture/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = jsonDecode(response.body);

      final localData = await db.query('lecture_table');

      Map localMap = {for (var item in localData) item['Lec_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['lec_id']];

        if (localItem == null) {
          batch.insert('lecture_table', {
            'Lec_id': apiItem['lec_id'],
            'Sub_id': apiItem['sub_id'],
            'Teach_id': apiItem['teach_id'],
            'Class_id': apiItem['class_id'],
          });
        } else {
          bool isDifferent =
              localItem['Sub_id'] != apiItem['sub_id'] ||
              localItem['Teach_id'] != apiItem['teach_id'] ||
              localItem['Class_id'] != apiItem['class_id'];

          if (isDifferent) {
            batch.update(
              'lecture_table',
              {
                'Sub_id': apiItem['sub_id'],
                'Teach_id': apiItem['teach_id'],
                'Class_id': apiItem['class_id'],
              },
              where: 'Lec_id = ?',
              whereArgs: [apiItem['lec_id']],
            );
          }
        }
      }

      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncLessonsSafe() async {
    Database db = await Dbhelber.createDataBaase();

    final response = await http
        .get(Uri.parse('$baseUrl/Lessons/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = jsonDecode(response.body);

      final localData = await db.query('Lessons');

      Map localMap = {for (var item in localData) item['less_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['less_id']];

        if (localItem == null) {
          batch.insert('Lessons', {
            'less_id': apiItem['less_id'],
            'lec_id': apiItem['lec_id'],
            'lesson': apiItem['lesson_title'],
            'attachment': apiItem['lesson_file'],
            'date_less': apiItem['lesson_date'],
          });
        } else {
          bool isDifferent =
              localItem['lec_id'] != apiItem['lec_id'] ||
              localItem['lesson'] != apiItem['lesson_title'] ||
              localItem['attachment'] != apiItem['lesson_file'] ||
              localItem['date_less'] != apiItem['lesson_date'];

          if (isDifferent) {
            batch.update(
              'Lessons',
              {
                'lec_id': apiItem['lec_id'],
                'lesson': apiItem['lesson_title'],
                'attachment': apiItem['lesson_file'],
                'date_less': apiItem['lesson_date'],
              },
              where: 'less_id = ?',
              whereArgs: [apiItem['less_id']],
            );
          }
        }
      }

      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncHomeworkSafe() async {
    Database db = await Dbhelber.createDataBaase();

    final response = await http
        .get(Uri.parse('$baseUrl/Homework/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = jsonDecode(response.body);

      final localData = await db.query('Homeworks');

      Map localMap = {for (var item in localData) item['Hw_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['hw_id']];

        if (localItem == null) {
          batch.insert('Homeworks', {
            'Hw_id': apiItem['hw_id'],
            'Lec_id': apiItem['lec_id'],
            'Homework_text': apiItem['homework_text'],
            'date_hw': apiItem['date'],
          });
        } else {
          bool isDifferent =
              localItem['Lec_id'] != apiItem['lec_id'] ||
              localItem['Homework_text'] != apiItem['homework_text'] ||
              localItem['date_hw'] != apiItem['date'];

          if (isDifferent) {
            batch.update(
              'Homeworks',
              {
                'Lec_id': apiItem['lec_id'],
                'Homework_text': apiItem['homework_text'],
                'date_hw': apiItem['date'],
              },
              where: 'Hw_id = ?',
              whereArgs: [apiItem['hw_id']],
            );
          }
        }
      }

      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncDegreesSafe() async {
    Database db = await Dbhelber.createDataBaase();

    final response = await http
        .get(Uri.parse('$baseUrl/Degrees/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = jsonDecode(response.body);

      final localData = await db.query('Degrees_table');

      Map localMap = {for (var item in localData) item['Deg_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['deg_id']];

        if (localItem == null) {
          batch.insert('Degrees_table', {
            'Deg_id': apiItem['deg_id'],
            'Stu_id': apiItem['stu_id'],
            'Sub_id': apiItem['sub_id'],
            'Class_id': apiItem['class_id'],
            'month': apiItem['month'],
            'Homework_deg': apiItem['homework_deg'],
            'Anser_deg': apiItem['answer_deg'],
            'Exsam_deg': apiItem['exam_deg'],
            'Attend_deg': apiItem['attend_deg'],
          });
        } else {
          bool isDifferent =
              localItem['Stu_id'] != apiItem['stu_id'] ||
              localItem['Sub_id'] != apiItem['sub_id'] ||
              localItem['Class_id'] != apiItem['class_id'] ||
              localItem['month'] != apiItem['month'] ||
              localItem['Homework_deg'] != apiItem['homework_deg'] ||
              localItem['Anser_deg'] != apiItem['answer_deg'] ||
              localItem['Exsam_deg'] != apiItem['exam_deg'] ||
              localItem['Attend_deg'] != apiItem['attend_deg'];

          if (isDifferent) {
            batch.update(
              'Degrees_table',
              {
                'Stu_id': apiItem['stu_id'],
                'Sub_id': apiItem['sub_id'],
                'Class_id': apiItem['class_id'],
                'month': apiItem['month'],
                'Homework_deg': apiItem['homework_deg'],
                'Anser_deg': apiItem['answer_deg'],
                'Exsam_deg': apiItem['exam_deg'],
                'Attend_deg': apiItem['attend_deg'],
              },
              where: 'Deg_id = ?',
              whereArgs: [apiItem['deg_id']],
            );
          }
        }
      }

      await batch.commit(noResult: true);
    }
  }

  static Future<void> syncMessagesSafe() async {
    Database db = await Dbhelber.createDataBaase();

    final response = await http
        .get(Uri.parse('$baseUrl/Messages/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List apiData = jsonDecode(response.body);

      final localData = await db.query('Message_table');

      Map localMap = {for (var item in localData) item['Msg_id']: item};

      Batch batch = db.batch();

      for (var apiItem in apiData) {
        var localItem = localMap[apiItem['msg_id']];

        if (localItem == null) {
          batch.insert('Message_table', {
            'Msg_id': apiItem['msg_id'],
            'from_user': apiItem['from_user'],
            'to_user': apiItem['to_user'],
            'Msg_text': apiItem['msg_text'],
            'Msg_type': apiItem['msg_type'],
            'date': apiItem['sent_date'],
          });
        } else {
          bool isDifferent =
              localItem['from_user'] != apiItem['from_user'] ||
              localItem['to_user'] != apiItem['to_user'] ||
              localItem['Msg_text'] != apiItem['msg_text'] ||
              localItem['Msg_type'] != apiItem['msg_type'] ||
              localItem['date'] != apiItem['sent_date'];

          if (isDifferent) {
            batch.update(
              'Message_table',
              {
                'from_user': apiItem['from_user'],
                'to_user': apiItem['to_user'],
                'Msg_text': apiItem['msg_text'],
                'Msg_type': apiItem['msg_type'],
                'date': apiItem['sent_date'],
              },
              where: 'Msg_id = ?',
              whereArgs: [apiItem['msg_id']],
            );
          }
        }
      }

      await batch.commit(noResult: true);
    }
  }

  static Future<int> getMaxLecId() async {
    final response = await http
        .get(Uri.parse('$baseUrl/Lecture/GetAll'))
        .timeout(Duration(seconds: 50));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);

      // استخراج أكبر id
      int maxId = data
          .map((e) => e['lec_id'] as int)
          .reduce((a, b) => a > b ? a : b);

      return maxId;
    } else {
      throw Exception('فشل جلب البيانات');
    }
  }
}
