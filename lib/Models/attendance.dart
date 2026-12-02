import '../Models/student.dart';
import '../service/sync_service.dart';
import '../service/dbhelber.dart';

class Attendance {
  int AttId;
  int StuId;
  String name;
  int isAttend;
  String because;
  String date;

  Attendance({
    required this.AttId,
    required this.StuId,
    required this.name,
    required this.isAttend,
    required this.because,
    required this.date,
  });
  factory Attendance.fromMap(map) {
    return Attendance(
      AttId: map["Att_id"],
      StuId: map["Stu_id"],
      name: map["Stu_name"],
      isAttend: map["isAttend"],
      because: map["because"],
      date: map['dates'],
    );
  }

  static Future<List<Attendance>> getAllAttendance() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? Attendanc = await Dbhelber.db?.rawQuery("""
                SELECT Att_id, Attendance_table.Stu_id, isAttend, because, Stu_name, dates
                FROM Students, Attendance_table 
                WHERE Students.Stu_id = Attendance_table.Stu_id""");

    List<Attendance> attendance = [];

    for (var i = 0; i < Attendanc!.length; i++) {
      attendance.add(Attendance.fromMap(Attendanc[i]));
    }
    return attendance;
  }

  // جلب الطلاب بناءً على الفصل وتاريخ اليوم
  static Future<List<Attendance>> getAttendanceByDateAndClass(
    String date,
    int classId,
  ) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    // نستخدم LEFT JOIN لضمان ظهور كل طلاب الفصل حتى لو لم يتم تحضيرهم اليوم
    List<Map<String, Object?>>? result = await Dbhelber.db?.rawQuery(
      """
      SELECT A.Att_id, S.Stu_id, S.Stu_name, A.isAttend, A.because, A.dates
      FROM Students S, Classes C, Attendance_table A
      WHERE S.Class_id = C.Class_id
      ANd S.Stu_id = A.Stu_id
      AND A.dates = ?
      AND C.Class_name = ?
    """,
      [date, classId],
    );

    return result!.map((map) => Attendance.fromMap(map)).toList();
  }

  static Future<void> saveAttendanceList(
    List<int> list,
    List<Student> stu,
    String date,
  ) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    for (int i = 0; i < stu.length; i++) {
      // حفظ محلي
      await Dbhelber.db?.rawInsert(
        """
        INSERT OR REPLACE INTO Attendance_table (Stu_id, isAttend, because, dates)
        VALUES (?, ?, ?, ?)
      """,
        [stu[i].stuId, list[i], "", date],
      );

      // إرسال للسيرفر
      await SyncService.postData('Attendance/Add', {
        "stu_id": stu[i].stuId,
        "is_attend": list[i],
        "because": "",
        "date": date,
      });
    }
  }

  static Future<List<Map<String, dynamic>>> getStudentsAttendanceStatus(
    String date,
    int classId,
  ) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    final result = await Dbhelber.db!.rawQuery(
      """
    SELECT 
      S.Stu_id,
      S.Stu_name,
      S.Emage,
      S.state,
      S.phone,
      C.Class_id,
      C.Class_name,
      C.Group_name,
      A.isAttend,
      A.dates
    FROM Students S
    INNER JOIN Classes C 
        ON S.Class_id = C.Class_id
    LEFT JOIN Attendance_table A
        ON S.Stu_id = A.Stu_id
        AND A.dates = ?
    WHERE C.Class_id = ?
    """,
      [date, classId],
    );

    return result;
  }
}
