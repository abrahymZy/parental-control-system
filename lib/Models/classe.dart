import '../service/dbhelber.dart';

class Classe {
  int classId;
  String className;
  String groupName;
  int stuCount;

  Classe({
    required this.classId,
    required this.className,
    required this.groupName,
    required this.stuCount,
  });
  factory Classe.fromMap(map) {
    return Classe(
      classId: map["Class_id"],
      className: map["Class_name"],
      groupName: map["Group_name"],
      stuCount: map["Count_stu"],
    );
  }

  static Future<List<Classe>> getAllManagment() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? classes = await Dbhelber.db?.query("Classes");
    List<Classe> classe = [];

    for (var i = 0; i < classes!.length; i++) {
      classe.add(Classe.fromMap(classes[i]));
    }
    return classe;
  }

  // دالة لجلب الفصول التي يدرسها مدرس معين
  static Future<List<Classe>> getClassesForTeacher(int teacherId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? classesMap = await Dbhelber.db?.rawQuery('''
      SELECT DISTINCT Classes.* 
      FROM Classes 
      INNER JOIN lecture_table ON Classes.Class_id = lecture_table.Class_id 
      WHERE lecture_table.Teach_id = ?
    ''', [teacherId]);

    List<Classe> classeList = [];
    if (classesMap != null) {
      for (var map in classesMap) {
        classeList.add(Classe.fromMap(map));
      }
    }
    return classeList;
  }
}
