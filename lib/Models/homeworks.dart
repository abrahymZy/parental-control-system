import '../service/dbhelber.dart';
import '../service/sync_service.dart';

class HomeWorks {
  int hwId;
  int lecId;
  int classId;
  int subId;
  String className = "";
  String subName = "";
  String homeworkText = "";
  String dateHw = "";
  HomeWorks({
    required this.hwId,
    required this.lecId,
    required this.classId,
    required this.subId,
    required this.className,
    required this.subName,
    required this.homeworkText,
    required this.dateHw,
  });

  factory HomeWorks.fromMap(map) {
    return HomeWorks(
      hwId: map["Hw_id"],
      lecId: map["Lec_id"],
      classId: map["Class_id"],
      subId: map["Sub_id"],
      className: map["Class_name"],
      subName: map["Sub_name"],
      homeworkText: map["Homework_text"],
      dateHw: map["date_hw"],
    );
  }

  static Future<List<HomeWorks>> getAllHomeWork() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? homework = await Dbhelber.db!.rawQuery('''
       SELECT Homeworks.Hw_id,Homeworks.Lec_id,lecture_table.Class_id,lecture_table.Sub_id,
       Class_name,Sub_name,Homework_text,date_hw
        from Classes,Homeworks,lecture_table,Subjects
        WHERE Classes.Class_id=lecture_table.Class_id
        AND lecture_table.Lec_id=Homeworks.Lec_id
        AND Subjects.Sub_id=lecture_table.Sub_id;
      ''');
    List<HomeWorks> homeworks = [];
    for (var i = 0; i < homework.length; i++) {
      homeworks.add(HomeWorks.fromMap(homework[i]));
    }
    return homeworks;
  }

  static Future<List<HomeWorks>> getAllHomeWorByClaas(int classId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? homework = await Dbhelber.db!.rawQuery('''
       SELECT Homeworks.Hw_id,Homeworks.Lec_id,lecture_table.Class_id,lecture_table.Sub_id,
       Class_name,Sub_name,Homework_text,date_hw
        from Classes,Homeworks,lecture_table,Subjects
        WHERE Classes.Class_id=lecture_table.Class_id
        AND lecture_table.Lec_id=Homeworks.Lec_id
        AND Subjects.Sub_id=lecture_table.Sub_id
         AND Classes.Class_id = ${classId.toString()};
      ''');
    List<HomeWorks> homeworks = [];
    for (var i = 0; i < homework.length; i++) {
      homeworks.add(HomeWorks.fromMap(homework[i]));
    }
    return homeworks;
  }

  static Future<bool> insertHomeWork(
    int lecId,
    String homeworkText,
    String dateHw,
    int classId
  ) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("Homeworks", {
      "Lec_id": lecId,
      "Homework_text": homeworkText,
      "date_hw": dateHw,
    });
    String day = "";
    int numberDay = DateTime.now().weekday;

    switch(numberDay){
      case 1:
        day="الاحد";
        break;
      case 2:
        day="الاثنين";
        break;
      case 3:
        day="الثلاثاء";
        break;
      case 4:
        day="الاربعاء";
        break;
      case 5:
        day="الخميس";
        break;
      case 6:
        day="الجمعة";
        break;
      case 7:
        day="السبت";
        break;
    }

    return await SyncService.postData('Homework/Add', {
      "lec_id": lecId,
      "homework_text": homeworkText,
      "date": dateHw,
      "day": day,
      "Class_id":classId
    });

  }

  static Future<List<HomeWorks>> getHomeWorkForTeacher(int teacherId) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? homework = await Dbhelber.db!.rawQuery('''
       SELECT Homeworks.Hw_id,Homeworks.Lec_id,lecture_table.Class_id,lecture_table.Sub_id,
       Class_name,Sub_name,Homework_text,date_hw
        from Classes,Homeworks,lecture_table,Subjects
        WHERE Classes.Class_id=lecture_table.Class_id
        AND lecture_table.Lec_id=Homeworks.Lec_id
        AND Subjects.Sub_id=lecture_table.Sub_id
        AND lecture_table.Teach_id = ?;
      ''', [teacherId]);
    List<HomeWorks> homeworks = [];
    for (var i = 0; i < homework.length; i++) {
      homeworks.add(HomeWorks.fromMap(homework[i]));
    }
    return homeworks;
  }
}
