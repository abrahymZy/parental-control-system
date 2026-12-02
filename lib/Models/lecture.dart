import '../service/sync_service.dart';
import '../service/dbhelber.dart';

class Lecture {
  int lecId;
  int subId;
  int teachId;
  String teachName;
  int classId;

  Lecture({
    required this.lecId,
    required this.classId,
    required this.teachId,
    required this.teachName,
    required this.subId,
  });

  factory Lecture.fromMap(map) {
    return Lecture(
      lecId: map["Lec_id"],
      classId: map["Class_id"],
      teachId: map["Teach_id"],
      teachName: map["Teach_name"],
      subId: map["Sub_id"],
    );
  }

  static Future<List<Lecture>> getAllManagment() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? lectur = await Dbhelber.db?.rawQuery(
      '''  SELECT lecture_table.Lec_id,lecture_table.Class_id,lecture_table.Teach_id,Teach_name,lecture_table.Sub_id
          from lecture_table,Classes,Teachers,Subjects
          WHERE lecture_table.Class_id==Classes.Class_id
          AND lecture_table.Teach_id==Teachers.Teach_id
          AND lecture_table.Sub_id==Subjects.Sub_id;''',
    );
    List<Lecture> lecture = [];

    for (var i = 0; i < lectur!.length; i++) {
      lecture.add(Lecture.fromMap(lectur[i]));
    }
    return lecture;
  }

  static Future<bool> insertLecture(int classId, int teachId, int subId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("lecture_table", {
      "Class_id": classId,
      "Sub_id": subId,
      "Teach_id": teachId,
    });

    return await SyncService.postData('Lecture/Add', {
      "class_id": classId,
      "sub_id": subId,
      "teach_id": teachId,
    });

  }

  static Future<int> maxLecture() async {
    dynamic data = await Dbhelber.db!.rawQuery(
      "SELECT max(Lec_id) as maxId from lecture_table",
    );
    return data[0]["maxId"];
  }

  static Future<List<Map<String, Object?>>> getLectureByTeacherId(int teachId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    return await Dbhelber.db!.rawQuery('''SELECT Sub_name, Lec_id, Class_id
                    FROM Subjects, lecture_table, Classes
                    WHERE lecture_table.Class_id = Classes.Class_id
                    AND lecture_table.Sub_id = Subjects.Sub_id
                    AND lecture_table.Teach_id = ?''',[teachId]);
  }
}
