import '../service/dbhelber.dart';

class Teacher {
  int teach_Id;
  String teach_Name = "";
  String Image = "";
  int State = 0;
  String Phone = "";

  Teacher({
    required this.teach_Id,
    required this.teach_Name,
    required this.Image,
    required this.State,
    required this.Phone,
  });

  factory Teacher.fromMap(map) {
    return Teacher(
      teach_Id: map["Teach_id"],
      teach_Name: map["Teach_name"],
      Image: map["image"] ?? "",
      State: map["state"],
      Phone: map["phone"],
    );
  }

  static Future<List<Teacher>> getAllTeachers() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? teachers = await Dbhelber.db?.query("Teachers");
    List<Teacher> teacher = [];

    for (var i = 0; i < teachers!.length; i++) {
      teacher.add(Teacher.fromMap(teachers[i]));
    }
    return teacher;
  }

}
