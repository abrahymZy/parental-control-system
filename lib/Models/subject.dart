import '../service/dbhelber.dart';

class Subject {
  int subId;
  String subName = "";
  int classId;

  Subject({required this.subId, required this.subName, required this.classId});

  factory Subject.fromMap(map) {
    return Subject(
      subId: map["Sub_id"],
      subName: map["Sub_name"],
      classId: map["Class_id"],
    );
  }

  static Future<List<Subject>> getAllSubjects() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? subject = await Dbhelber.db?.query("Subjects");
    List<Subject> subjects = [];

    for (var i = 0; i < subject!.length; i++) {
      subjects.add(Subject.fromMap(subject[i]));
    }
    return subjects;
  }

  static Future<List<Subject>> getSubjectsByClassId(int classId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? subject = await Dbhelber.db?.query(
      "Subjects",
      where: "Class_id = ?",
      whereArgs: [classId],
    );
    List<Subject> subjects = [];

    for (var i = 0; i < subject!.length; i++) {
      subjects.add(Subject.fromMap(subject[i]));
    }
    return subjects;
  }

  static Future<List<Subject>> getSubjectsByTeachertId(int teachId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? subject = await Dbhelber.db?.rawQuery(
      """SELECT DISTINCT Sub_name, Subjects.Sub_id, Subjects.Class_id
        FROM Subjects, lecture_table
        WHERE lecture_table.Sub_id = Subjects.Sub_id
        AND lecture_table.Teach_id = ?""",
      [teachId],
    );

    List<Subject> subjects = [];

    for (var i = 0; i < subject!.length; i++) {
      subjects.add(Subject.fromMap(subject[i]));
    }
    return subjects;
  }
}
