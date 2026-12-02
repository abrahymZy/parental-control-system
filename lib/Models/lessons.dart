import 'dart:typed_data';
import 'dart:convert';
import '../service/sync_service.dart';
import '../service/dbhelber.dart';

class Lessons {
  int lessId;
  int lecId;
  int classId;
  int subId;
  String className = "";
  String subName = "";
  String lessonTitel = "";
  Uint8List? attachment; // الملف الفعلي (BLOB)
  String lessonText = "";
  String dateLess = "";

  Lessons({
    required this.lessId,
    required this.lecId,
    required this.classId,
    required this.className,
    required this.subId,
    required this.subName,
    required this.lessonTitel,
    this.attachment,
    required this.lessonText,
    required this.dateLess,
  });

  // تحويل من Map إلى كائن
  factory Lessons.fromMap(Map<String, dynamic> map) {
    Uint8List? attachmentData;
    if (map["attachment"] != null) {
      if (map["attachment"] is String) {
        try {
          attachmentData = base64Decode(map["attachment"]);
        } catch (e) {
          print("Error decoding attachment: $e");
          attachmentData = null;
        }
      } else if (map["attachment"] is Uint8List) {
        attachmentData = map["attachment"];
      } else if (map["attachment"] is List) {
        attachmentData = Uint8List.fromList(List<int>.from(map["attachment"]));
      }
    }

    return Lessons(
      lessId: map["less_id"],
      lecId: map["lec_id"],
      classId: map["Class_id"],
      subId: map["Sub_id"],
      className: map["Class_name"],
      subName: map["Sub_name"],
      lessonTitel: map["lesson"],
      attachment: attachmentData, // تم معالجة البيانات هنا
      lessonText: map["lesson_text"] ?? "",
      dateLess: map["date_less"],
    );
  }

  // الحصول على جميع الدروس
  static Future<List<Lessons>> getAllLessons() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    List<Map<String, Object?>>? lesson = await Dbhelber.db?.rawQuery('''
     SELECT Lessons.less_id, Lessons.lec_id, lecture_table.Class_id, lecture_table.Sub_id,
            Classes.Class_name, Subjects.Sub_name, Lessons.lesson, Lessons.attachment, 
            Lessons.lesson_text, Lessons.date_less
       FROM Classes
       JOIN lecture_table ON Classes.Class_id = lecture_table.Class_id
       JOIN Lessons ON lecture_table.Lec_id = Lessons.lec_id
       JOIN Subjects ON lecture_table.Sub_id = Subjects.Sub_id;
    ''');

    List<Lessons> lessons = [];
    if (lesson != null) {
      for (var item in lesson) {
        lessons.add(Lessons.fromMap(item));
      }
    }
    return lessons;
  }

  // الحصول على الدروس حسب الصف
  static Future<List<Lessons>> getAllLessonsByClass(int classId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    List<Map<String, Object?>>? lesson = await Dbhelber.db?.rawQuery('''
       SELECT Lessons.less_id, Lessons.lec_id, lecture_table.Class_id, lecture_table.Sub_id,
              Classes.Class_name, Subjects.Sub_name, Lessons.lesson, Lessons.attachment, 
              Lessons.lesson_text, Lessons.date_less
         FROM Classes
         JOIN lecture_table ON Classes.Class_id = lecture_table.Class_id
         JOIN Lessons ON lecture_table.Lec_id = Lessons.lec_id
         JOIN Subjects ON lecture_table.Sub_id = Subjects.Sub_id
         WHERE Classes.Class_id = $classId;
    ''');

    List<Lessons> lessons = [];
    if (lesson != null) {
      for (var item in lesson) {
        lessons.add(Lessons.fromMap(item));
      }
    }
    return lessons;
  }

  // الحصول على الدروس حسب الصف والمادة
  static Future<List<Lessons>> getAllLessonsByClassAndBySubject(
      int classId, int subId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    List<Map<String, Object?>>? lesson = await Dbhelber.db?.rawQuery('''
       SELECT Lessons.less_id, Lessons.lec_id, lecture_table.Class_id, lecture_table.Sub_id,
              Classes.Class_name, Subjects.Sub_name, Lessons.lesson, Lessons.attachment, 
              Lessons.lesson_text, Lessons.date_less
         FROM Classes
         JOIN lecture_table ON Classes.Class_id = lecture_table.Class_id
         JOIN Lessons ON lecture_table.Lec_id = Lessons.lec_id
         JOIN Subjects ON lecture_table.Sub_id = Subjects.Sub_id
         WHERE Classes.Class_id = $classId
           AND lecture_table.Sub_id = $subId;
    ''');

    List<Lessons> lessons = [];
    if (lesson != null) {
      for (var item in lesson) {
        lessons.add(Lessons.fromMap(item));
      }
    }
    return lessons;
  }
  // الحصول على الدروس حسب الصف والمادة
  static Future<List<Lessons>> getAllLessonsByClassAndBySubjectAndByTeacher(
      int classId, int subId, int teachId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    List<Map<String, Object?>>? lesson = await Dbhelber.db?.rawQuery('''
       SELECT Lessons.less_id, Lessons.lec_id, lecture_table.Class_id, lecture_table.Sub_id,
              Classes.Class_name, Subjects.Sub_name, Lessons.lesson, Lessons.attachment, 
              Lessons.lesson_text, Lessons.date_less
         FROM Classes
         JOIN lecture_table ON Classes.Class_id = lecture_table.Class_id
         JOIN Lessons ON lecture_table.Lec_id = Lessons.lec_id
         JOIN Subjects ON lecture_table.Sub_id = Subjects.Sub_id
         WHERE Classes.Class_id = $classId
           AND lecture_table.Sub_id = $subId
           AND lecture_table.Teach_id = $teachId
    ''');

    List<Lessons> lessons = [];
    if (lesson != null) {
      for (var item in lesson) {
        lessons.add(Lessons.fromMap(item));
      }
    }
    return lessons;
  }

  // دالة الإضافة (BLOB)
  static Future<bool> insertLesson(
    int lecId,
    String lesson,
    Uint8List? attachment, // البايتات الفعلية
    String lessonText,
    String dateLess,
  ) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("Lessons", {
      "lec_id": lecId,
      "lesson": lesson,
      "attachment": attachment,
      "lesson_text": lessonText,
      "date_less": dateLess,
    });

    return await SyncService.postData('Lessons/Add', {
      "lec_id": lecId,
      "lesson_title": lesson,
      "lesson_file": (attachment == null )? "null": attachment, // Note: attachment is Uint8List, postData jsonEncodes it.
      "lesson_text": lessonText,
      "lesson_date": dateLess,
      "day":DateTime.now().day.toString(),
    });

  }

  // الحصول على الدروس حسب المدرس
  static Future<List<Lessons>> getLessonsForTeacher(int teacherId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    List<Map<String, Object?>>? lesson = await Dbhelber.db?.rawQuery('''
       SELECT Lessons.less_id, Lessons.lec_id, lecture_table.Class_id, lecture_table.Sub_id,
              Classes.Class_name, Subjects.Sub_name, Lessons.lesson, Lessons.attachment, 
              Lessons.lesson_text, Lessons.date_less
         FROM lecture_table, Lessons, Classes, Subjects
         WHERE lecture_table.Lec_id= Lessons.lec_id
         AND Classes.Class_id = lecture_table.Class_id
         AND Subjects.Sub_id = lecture_table.Sub_id
         AND lecture_table.Teach_id = ?
    ''', [teacherId]);

    List<Lessons> lessons = [];
    if (lesson != null) {
      for (var item in lesson) {
        lessons.add(Lessons.fromMap(item));
      }
    }
    return lessons;
  }
}
