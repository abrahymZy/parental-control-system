import 'package:final_project/Models/student.dart';
import 'package:final_project/Models/subject.dart';

import '../service/sync_service.dart';
import '../service/dbhelber.dart';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

class Degrees {
  int DegId;
  int StuId;
  int SubId;
  int ClassId;
  String month;
  double HomeworkDeg;
  double AnserDeg;
  double ExsamDeg;
  double AttendDeg;
  double total;
  int part;
  double endPart;
  String className;
  String stuName;
  String subName;

  Degrees({
    required this.DegId,
    required this.StuId,
    required this.SubId,
    required this.ClassId,
    required this.month,
    required this.HomeworkDeg,
    required this.AnserDeg,
    required this.ExsamDeg,
    required this.AttendDeg,
    required this.total,
    required this.part,
    required this.endPart,
    required this.className,
    required this.stuName,
    required this.subName,
  });

  factory Degrees.fromMap(map) {
    return Degrees(
      DegId: map["Deg_id"],
      StuId: map["Stu_id"],
      SubId: map["Sub_id"],
      ClassId: map["Class_id"],
      month: map["month"].toString(),
      HomeworkDeg: map["Homework_deg"] ?? -1,
      AnserDeg: map["Anser_deg"] ?? -1,
      ExsamDeg: map["Exsam_deg"] ?? -1,
      AttendDeg: map["Attend_deg"] ?? -1,
      total: map["total"] ?? -1,
      part: map["part"] ?? 1,
      endPart: map["end_part"] ?? -1,
      className: map["Class_name"],
      stuName: map["Stu_name"],
      subName: map["Sub_name"],
    );
  }

  static Future<List<Degrees>> getAllDegrees() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? degree = await Dbhelber.db?.rawQuery(
      """SELECT Degrees_table.*, Class_name, Stu_name, Sub_name
         FROM Degrees_table, Classes, Students, Subjects
         WHERE Degrees_table.Class_id = Classes.Class_id
         AND Degrees_table.Stu_id = Students.Stu_id
         AND Degrees_table.Sub_id = Subjects.Sub_id""",
    );

    List<Degrees> degrees = [];

    for (var i = 0; i < degree!.length; i++) {
      degrees.add(Degrees.fromMap(degree[i]));
    }

    return degrees;
  }

  static Future<List<Degrees>> getAllDegreesByStudent(int stuId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? degree = await Dbhelber.db?.rawQuery(
      """SELECT Degrees_table.*, Class_name, Stu_name, Sub_name
         FROM Degrees_table, Classes, Students, Subjects
         WHERE Degrees_table.Class_id = Classes.Class_id
         AND Degrees_table.Stu_id = Students.Stu_id
         AND Degrees_table.Sub_id = Subjects.Sub_id
         AND Degrees_table.Stu_id = $stuId""",
    );

    List<Degrees> degrees = [];

    for (var i = 0; i < degree!.length; i++) {
      degrees.add(Degrees.fromMap(degree[i]));
    }

    return degrees;
  }

  static Future<bool> insertDegree({
    required int stuId,
    required int subId,
    required int classId,
    required String month,
    required double homeworkDeg,
    required double anserDeg,
    required double exsamDeg,
    required double attendDeg,
    required double total,
    required int part,
    required double endPart,
  }) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("Degrees_table", {
      "Stu_id": stuId,
      "Sub_id": subId,
      "Class_id": classId,
      "month": month,
      "Homework_deg": homeworkDeg,
      "Anser_deg": anserDeg,
      "Exsam_deg": exsamDeg,
      "Attend_deg": attendDeg,
      "total": total,
      "part": part,
      "end_part": endPart,
    });

    return await SyncService.postData('Degrees/Add', {
      "stu_id": stuId,
      "sub_id": subId,
      "class_id": classId,
      "month": month,
      "homework_deg": homeworkDeg,
      "answer_deg": anserDeg,
      "exam_deg": exsamDeg,
      "attend_deg": attendDeg,
      "total": total,
      "part": part,
      "endPart": endPart,
    });
  }

  // داله تعديل درجات الطلاب
  Future<bool> updateDegree({
    int? subId,
    double? homework,
    double? anser,
    double? exsam,
    double? attend,
    int? part,
    double? endPart,
  }) async {
    Map<String, dynamic> updateData = {
      "Stu_id": StuId,
      "Sub_id": subId ?? SubId,
      "Class_id": ClassId,
      "month": DateTime.now().toIso8601String(),
      "part": part ?? this.part,
      "end_part": endPart ?? this.endPart,
    };

    if (endPart != -1) {
      double total =
          (homework ?? HomeworkDeg) +
          (anser ?? AnserDeg) +
          (exsam ?? ExsamDeg) +
          (attend ?? AttendDeg);

      updateData.addAll({
        "Homework_deg": homework ?? HomeworkDeg,
        "Anser_deg": anser ?? AnserDeg,
        "Exsam_deg": exsam ?? ExsamDeg,
        "Attend_deg": attend ?? AttendDeg,
        "total": total,
      });
    }

    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.update(
      "Degrees_table",
      updateData,
      where: "Deg_id = ?",
      whereArgs: [DegId],
    );

    return await SyncService.postData('Degrees/Update', {
      "deg_id": DegId,
      "stu_id": StuId,
      "sub_id": subId ?? SubId,
      "class_id": ClassId,
      "month": updateData["month"],
      "homework_deg": homework ?? HomeworkDeg,
      "answer_deg": anser ?? AnserDeg,
      "exam_deg": exsam ?? ExsamDeg,
      "attend_deg": attend ?? AttendDeg,
      "total": updateData["total"] ?? total,
      "part": part ?? this.part,
      "endPart": endPart ?? this.endPart,
    });
  }

  static Future<File?> _pickExcel() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      return file;
    }
    return null;
  }

  static Future<void> importExcelToDatabase(int subId, int classId) async {
    File? file = await _pickExcel();
    if (file == null) return;

    var bytes = file.readAsBytesSync();
    var excel = Excel.decodeBytes(bytes);

    // Excel format: Stu_name | Homework | Anser | Exam | Attend | Total | Part | End_part | Month
    for (var table in excel.tables.keys) {
      // Skip header row
      var rows = excel.tables[table]!.rows.skip(1).toList();

      for (var row in rows) {
        if (row[0] == null) continue; // Skip empty rows

        String stuName = row[0]!.value.toString();
        int stuId = await Student.getStudentIdByName(stuName);

        // Parse grade columns
        double homework = row[1] != null
            ? double.parse(row[1]!.value.toString())
            : 0.0;
        double anser = row[2] != null
            ? double.parse(row[2]!.value.toString())
            : 0.0;
        double exam = row[3] != null
            ? double.parse(row[3]!.value.toString())
            : 0.0;
        double attend = row[4] != null
            ? double.parse(row[4]!.value.toString())
            : 0.0;
        double total = row[5] != null
            ? double.parse(row[5]!.value.toString())
            : 0.0;
        int part = row[6] != null ? int.parse(row[6]!.value.toString()) : 0;
        double endPart = row[7] != null
            ? double.parse(row[7]!.value.toString())
            : 0.0;
        String month = DateTime.now().month.toString();

        // Insert grades for ALL subjects with the same data
        await SyncService.postData('Degrees/Add', {
          "stu_id": stuId,
          "sub_id": subId,
          "class_id": classId,
          "month": month,
          "homework_deg": homework,
          "answer_deg": anser,
          "exam_deg": exam,
          "attend_deg": attend,
          "total": total,
          "part": part,
          "endPart": endPart,
        });
      }
    }
  }

  static Future<void> importExcelToDatabaseForAllSubject(int classId) async {
    // Get all subjects for this class
    List<Subject> subjects = await Subject.getSubjectsByClassId(classId);

    if (subjects.isEmpty) {
      throw Exception("No subjects found for class $classId");
    }

    File? file = await _pickExcel();
    if (file == null) return;

    var bytes = file.readAsBytesSync();
    var excel = Excel.decodeBytes(bytes);

    // Excel format: Stu_name | Homework | Anser | Exam | Attend | Total | Part | End_part | Month
    for (var table in excel.tables.keys) {
      // Skip header row
      var rows = excel.tables[table]!.rows.skip(1).toList();

      for (var row in rows) {
        if (row[0] == null) continue; // Skip empty rows

        String stuName = row[0]!.value.toString();
        int stuId = await Student.getStudentIdByName(stuName);

        // Parse grade columns
        double homework = row[1] != null
            ? double.parse(row[1]!.value.toString())
            : 0.0;
        double anser = row[2] != null
            ? double.parse(row[2]!.value.toString())
            : 0.0;
        double exam = row[3] != null
            ? double.parse(row[3]!.value.toString())
            : 0.0;
        double attend = row[4] != null
            ? double.parse(row[4]!.value.toString())
            : 0.0;
        double total = row[5] != null
            ? double.parse(row[5]!.value.toString())
            : 0.0;
        int part = row[6] != null ? int.parse(row[6]!.value.toString()) : 0;
        double endPart = row[7] != null
            ? double.parse(row[7]!.value.toString())
            : 0.0;
        String month = row[8] != null
            ? row[8]!.value.toString()
            : DateTime.now().month.toString();

        // Insert grades for ALL subjects with the same data
        for (var subject in subjects) {
          await insertDegree(
            stuId: stuId,
            subId: subject.subId,
            classId: classId,
            month: month,
            homeworkDeg: homework,
            anserDeg: anser,
            exsamDeg: exam,
            attendDeg: attend,
            total: total,
            part: part,
            endPart: endPart,
          );
        }
      }
    }
  }
}
