import '../service/dbhelber.dart';

class Student {
  int stuId;
  String stuName = "";
  int classId;
  String image = "";
  int state = 0;
  String phone = "";
  String className = "";

  Student({
    required this.stuId,
    required this.stuName,
    required this.classId,
    required this.image,
    required this.state,
    required this.phone,
    required this.className,
  });
  factory Student.fromMap(map) {
    return Student(
      stuId: map["Stu_id"],
      stuName: map["Stu_name"],
      classId: map["Class_id"],
      image: map["Emage"] ?? "",
      state: map["state"],
      phone: map["phone"],
      className: map["Class_name"],
    );
  }

  static Future<List<Student>> getAllStudent() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? students = await Dbhelber.db?.rawQuery(
      """SELECT Students.*, Class_name
         FROM  Classes, Students
         WHERE Students.Class_id = Classes.Class_id""",
    );
    List<Student> student = [];

    for (var i = 0; i < students!.length; i++) {
      student.add(Student.fromMap(students[i]));
    }
    return student;
  }

  static Future<List<Student>> getAllStudentByClass(int classId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? students = await Dbhelber.db?.rawQuery(
      """SELECT Stu_id, Stu_name, Classes.Class_id as Class_id, Emage, state, phone, Class_name
         FROM  Classes, Students
         WHERE Students.Class_id = Classes.Class_id
         AND Classes.Class_id = $classId""",
    );
    List<Student> student = [];

    for (var i = 0; i < students!.length; i++) {
      student.add(Student.fromMap(students[i]));
    }
    return student;
  }

  static Future<int> getStudentIdByName(String stuName) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? students = await Dbhelber.db?.rawQuery(
      """SELECT Stu_id
         FROM  Students
         WHERE Stu_name = '$stuName'""",
    );

    return students![0]["Stu_id"] as int;
  }

  // دالة لجلب الطلاب بناءً على المدرس
  static Future<List<Student>> getStudentsForTeacher(int teacherId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? studentsMap = await Dbhelber.db?.rawQuery(
      """SELECT DISTINCT Students.Stu_id, Students.Stu_name, Classes.Class_id as Class_id, Students.Emage, Students.state, Students.phone, Classes.Class_name
         FROM Students
         JOIN Classes ON Students.Class_id = Classes.Class_id
         JOIN lecture_table ON Classes.Class_id = lecture_table.Class_id
         WHERE lecture_table.Teach_id = ?""",
         [teacherId]
    );

    List<Student> studentList = [];
    if (studentsMap != null) {
      for (var map in studentsMap) {
        studentList.add(Student.fromMap(map));
      }
    }
    return studentList;
  }

  // دالة لجلب بيانات طالب واحد بناءً على معرفه
  static Future<Student?> getStudentById(int stuId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? studentsMap = await Dbhelber.db?.rawQuery(
      """SELECT Students.*, Class_name
         FROM Classes, Students
         WHERE Students.Class_id = Classes.Class_id
         AND Students.Stu_id = ?""",
      [stuId]
    );

    if (studentsMap != null && studentsMap.isNotEmpty) {
      return Student.fromMap(studentsMap.first);
    }
    return null;
  }
}
