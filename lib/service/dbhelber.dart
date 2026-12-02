import 'package:sqflite/sqflite.dart';

class Dbhelber {
  static Database? db;
  static Future<Database> createDataBaase() async {
    try {
      db = await openDatabase(
        'schoolDone2.db',
        version: 2,
        onCreate: (db, version) async {
          // مستخدمين
          await db.execute('''
        CREATE TABLE user (
          user_id       text PRIMARY KEY,
          user_name     TEXT,
          password      TEXT NOT NULL,
          state    INTEGER DEFAULT (0) 
        );
        ''');

          // await db.insert("user", {
          //   "user_id": "1",
          //   "user_name": 'omer',
          //   "state": 1,
          //   "password": '77603',
          // });

          // await db.insert("user", {
          //   "user_id": "2",
          //   "user_name": 'Ali',
          //   "state": 1,
          //   "password": '77604',
          // });

          // await db.insert("user", {
          //   "user_id": "3",
          //   "user_name": 'mohummed',
          //   "state": 1,
          //   "password": '77605',
          // });

          // await db.insert("user", {
          //   "user_id": "s_1",
          //   "user_name": 'mosab',
          //   "state": 1,
          //   "password": '775210',
          // });

          // await db.insert("user", {
          //   "user_id": "t_1",
          //   "user_name": 'khaled',
          //   "state": 1,
          //   "password": '7111265',
          // });

          //  جدول المدرسين
          await db.execute('''
        CREATE TABLE Teachers (
          Teach_id       INTEGER PRIMARY KEY AUTOINCREMENT,
          Teach_name     TEXT,
          image    TEXT,
          state    INTEGER DEFAULT (0) ,
          phone       TEXT
        );
        ''');
          //  اضافة مدرسين
          // await db.insert("Teachers", {
          //   "Teach_name": 'أحمد دباعي',
          //   "image": 'pic1',
          //   "state": 1,
          //   "phone": '77606',
          // });
          // await db.insert("Teachers", {
          //   "Teach_name": 'فتحية',
          //   "image": 'pic2',
          //   "state": 1,
          //   "phone": '77607',
          // });
          // await db.insert("Teachers", {
          //   "Teach_name": 'عمر الفقيه',
          //   "image": 'pic3',
          //   "state": 1,
          //   "phone": '77608',
          // });
          // await db.insert("Teachers", {
          //   "Teach_name": 'عدنان الشامي',
          //   "image": 'pic4',
          //   "state": 0,
          //   "phone": '77609',
          // });
          // await db.insert("Teachers", {
          //   "Teach_name": 'منصور تركي',
          //   "image": 'pic5',
          //   "state": 1,
          //   "phone": '77610',
          // });
          // await db.insert("Teachers", {
          //   "Teach_name": 'حموده هبة',
          //   "image": 'pic5',
          //   "state": 1,
          //   "phone": '77611',
          // });

          // جدول الطلاب
          await db.execute('''
        CREATE TABLE Students (
            Stu_id    INTEGER PRIMARY KEY AUTOINCREMENT,
            Stu_name  TEXT,
            Class_id  INTEGER REFERENCES Classes (Class_id),
            Emage  TEXT,
            state INTEGER DEFAULT (0) ,
            phone    TEXT
        );''');
          //  اضافة طلاب
          // await db.insert("Students", {
          //   "Stu_name": 'لقمان',
          //   "Class_id": '2',
          //   "Emage": 'pic1',
          //   "state": 1,
          //   "phone": '77612',
          // });
          // await db.insert("Students", {
          //   "Stu_name": 'علي',
          //   "Class_id": '2',
          //   "Emage": 'pic2',
          //   "state": 1,
          //   "phone": '77613',
          // });
          // await db.insert("Students", {
          //   "Stu_name": 'محمد',
          //   "Class_id": '1',
          //   "Emage": 'pic3',
          //   "state": 1,
          //   "phone": '77614',
          // });
          // await db.insert("Students", {
          //   "Stu_name": 'سعيد',
          //   "Class_id": '1',
          //   "Emage": 'pic3',
          //   "state": 1,
          //   "phone": '77615',
          // });
          // await db.insert("Students", {
          //   "Stu_name": 'مصعب',
          //   "Class_id": '1',
          //   "Emage": 'pic3',
          //   "state": 1,
          //   "phone": '77616',
          // });
          // await db.insert("Students", {
          //   "Stu_name": 'ابراهيم',
          //   "Class_id": '1',
          //   "Emage": 'pic3',
          //   "state": 1,
          //   "phone": '77617',
          // });

          await db.execute('''
        CREATE TABLE Classes (
          Class_id INTEGER PRIMARY KEY AUTOINCREMENT,
          Class_name TEXT,
          Group_name TEXT,
          Count_stu INTEGER
        );
        ''');
          //  اضافة صفوف
          // await db.insert("Classes", {
          //   "Class_name": 'first',
          //   "Group_name": 'a',
          //   'Count_stu': 20,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'first',
          //   "Group_name": 'b',
          //   'Count_stu': 15,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'second',
          //   "Group_name": 'a',
          //   'Count_stu': 25,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'second',
          //   "Group_name": 'b',
          //   'Count_stu': 20,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'third',
          //   "Group_name": 'a',
          //   'Count_stu': 30,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'third',
          //   "Group_name": 'b',
          //   'Count_stu': 18,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'forth',
          //   "Group_name": 'a',
          //   'Count_stu': 25,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'forth',
          //   "Group_name": 'b',
          //   'Count_stu': 15,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'fifth',
          //   "Group_name": 'a',
          //   'Count_stu': 30,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'fifth',
          //   "Group_name": 'b',
          //   'Count_stu': 20,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'sexth',
          //   "Group_name": 'a',
          //   'Count_stu': 20,
          // });
          // await db.insert("Classes", {
          //   "Class_name": 'sexth',
          //   "Group_name": 'b',
          //   'Count_stu': 20,
          // });

          // جدول المواد
          await db.execute('''
          CREATE TABLE Subjects (
              Sub_id   INTEGER PRIMARY KEY AUTOINCREMENT,
              Sub_name TEXT ,
              Class_id INTEGER REFERENCES Classes (Class_id)
          );''');
          //  اضافة مواد
          // await db.insert("Subjects", {"Sub_name": 'قرأن كريم', "Class_id": 2});
          // await db.insert("Subjects", {"Sub_name": 'إسلامية', "Class_id": 2});
          // await db.insert("Subjects", {"Sub_name": 'لغة عربية', "Class_id": 2});
          // await db.insert("Subjects", {"Sub_name": 'حساب', "Class_id": 2});
          // await db.insert("Subjects", {"Sub_name": 'وطنية', "Class_id": 2});
          // await db.insert("Subjects", {"Sub_name": 'انجليزي', "Class_id": 1});
          // await db.insert("Subjects", {"Sub_name": 'رسم', "Class_id": 1});

          await db.execute('''
          CREATE TABLE lecture_table (
              Lec_id   INTEGER PRIMARY KEY,
              Class_id INTEGER REFERENCES Classes (Class_id),
              Sub_id INTEGER REFERENCES Subjects (Sub_id),
              Teach_id INTEGER REFERENCES Teachers (Teach_id)
          );''');

          // await db.insert("lecture_table", {
          //   "Class_id": 1,
          //   "Sub_id": 1,
          //   "Teach_id": 1,
          // });

          // await db.insert("lecture_table", {
          //   "Class_id": 1,
          //   "Sub_id": 2,
          //   "Teach_id": 2,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 1,
          //   "Sub_id": 3,
          //   "Teach_id": 3,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 1,
          //   "Sub_id": 4,
          //   "Teach_id": 4,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 2,
          //   "Sub_id": 1,
          //   "Teach_id": 1,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 2,
          //   "Sub_id": 2,
          //   "Teach_id": 2,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 2,
          //   "Sub_id": 3,
          //   "Teach_id": 3,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 2,
          //   "Sub_id": 4,
          //   "Teach_id": 4,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 3,
          //   "Sub_id": 4,
          //   "Teach_id": 4,
          // });
          // await db.insert("lecture_table", {
          //   "Class_id": 3,
          //   "Sub_id": 4,
          //   "Teach_id": 4,
          // });

          // جدول الدروس===============================================
          await db.execute('''
       CREATE TABLE Lessons (
          less_id      INTEGER PRIMARY KEY,
          lec_id       INTEGER REFERENCES lecture_table (Lec_id),
          lesson       TEXT,
          attachment   BLOB,          -- يحتوي على البيانات الفعلية للصورة أو PDF
          lesson_text  TEXT,
          date_less    date            -- تخزين التاريخ والوقت كسلسلة
            );''');
          //  file_type    TEXT,          -- "image" أو "pdf"

          // await db.insert("Lessons", {
          //   "lec_id": 1,
          //   "lesson": "aa",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة ",
          //   "date_less": "2/1/2025|m.2:30",
          // });

          // await db.insert("Lessons", {
          //   "lec_id": 2,
          //   "lesson": "bb",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });
          // await db.insert("Lessons", {
          //   "lec_id": 3,
          //   "lesson": "cc",
          //   "lesson_text":
          //       "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });
          // await db.insert("Lessons", {
          //   "lec_id": 4,
          //   "lesson": "dd",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });
          // await db.insert("Lessons", {
          //   "lec_id": 5,
          //   "lesson": "ee",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });
          // await db.insert("Lessons", {
          //   "lec_id": 6,
          //   "lesson": "ff",
          //   "lesson_text":
          //       "قرآن:  سورة القارعة: حفظ السورة ومعاني الكلمات سورة القارعة: حفظ السورة ومعاني الكلمات سورة القارعة: حفظ السورة ومعاني الكلمات سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });
          // await db.insert("Lessons", {
          //   "lec_id": 7,
          //   "lesson": "gg",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة",
          //   "date_less": "2/1/2025|m.2:30",
          // });

          // await db.insert("Lessons", {
          //   "lec_id": 8,
          //   "lesson": "hh",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });
          // await db.insert("Lessons", {
          //   "lec_id": 9,
          //   "lesson": "ii",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });
          // await db.insert("Lessons", {
          //   "lec_id": 10,
          //   "lesson": "jj",
          //   "lesson_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_less": "2/1/2025|m.2:30",
          // });

          // جدول الواجبات
          await db.execute('''
          CREATE TABLE Homeworks (
              Hw_id    INTEGER PRIMARY KEY,
              Lec_id   INTEGER REFERENCES lecture_table (Lec_id),
              Homework_text TEXT,
              date_hw TEXT
          );''');

          // await db.insert("Homeworks", {
          //   "Lec_id": 1,
          //   "title_homework": "aa",
          //   "Homework_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 2,
          //   "title_homework": "bb",
          //   "Homework_text":
          //       "اسلامية: سورة القارعة: حفظ السورة ومعاني الكلمات التي من خلالها تمكن الطلاب من الاجنهاد ولا بد من حفظها جيدا من اجل ان ياتي الاسبوع القاجم حافظها كلها",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 3,
          //   "title_homework": "cc",
          //   "Homework_text": "لغة عربية: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 4,
          //   "title_homework": "dd",
          //   "Homework_text": "حساب: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 5,
          //   "title_homework": "ee",
          //   "Homework_text": "قرآن: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 6,
          //   "title_homework": "ff",
          //   "Homework_text": "اسلامية: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 7,
          //   "title_homework": "gg",
          //   "Homework_text": "لغة عربية: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 8,
          //   "title_homework": "hh",
          //   "Homework_text": "حساب: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 9,
          //   "title_homework": "ii",
          //   "Homework_text": "حساب: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });
          // await db.insert("Homeworks", {
          //   "Lec_id": 10,
          //   "title_homework": "jj",
          //   "Homework_text": "حساب: سورة القارعة: حفظ السورة ومعاني الكلمات",
          //   "date_hw": "2/1/2025|m.2:30",
          // });

          // جدول الحضور والغياب
          await db.execute('''
          CREATE TABLE Attendance_table (
              Att_id    INTEGER PRIMARY KEY AUTOINCREMENT,
              Stu_id    INTEGER REFERENCES Students (Stu_id),
              isAttend  INTEGER DEFAULT (0) ,
              because TEXT,
              dates TEXT
          );''');

          // await db.insert("Attendance_table", {
          //   "Stu_id": 1,
          //   "isAttend": 1,
          //   "because": "",
          //   "dates": "2026/3/12",
          // });
          // await db.insert("Attendance_table", {
          //   "Stu_id": 2,
          //   "isAttend": 1,
          //   "because": "",
          //   "dates": "2026/3/12",
          // });
          // await db.insert("Attendance_table", {
          //   "Stu_id": 3,
          //   "isAttend": 1,
          //   "because": "",
          //   "dates": "2026/3/12",
          // });
          // await db.insert("Attendance_table", {
          //   "Stu_id": 4,
          //   "isAttend": 0,
          //   "because": "",
          //   "dates": "2026/3/12",
          // });
          // await db.insert("Attendance_table", {
          //   "Stu_id": 5,
          //   "isAttend": 1,
          //   "because": "",
          //   "dates": "2026/3/12",
          // });
          // await db.insert("Attendance_table", {
          //   "Stu_id": 6,
          //   "isAttend": 0,
          //   "because": "",
          //   "dates": "2026/3/12",
          // });
          // await db.insert("Attendance_table", {
          //   "Stu_id": 7,
          //   "isAttend": 1,
          //   "because": "",
          //   "dates": "2026/3/12",
          // });

          // جدول  الدرجات
          await db.execute('''
          CREATE TABLE Degrees_table (
              Deg_id    INTEGER PRIMARY KEY,
              Stu_id    INTEGER REFERENCES Students (Stu_id),
              Sub_id    INTEGER REFERENCES Subject (Sub_id),
              Class_id  INTEGER REFERENCES Classes (Class_id),
              month  date,
              Homework_deg  REAL (20, 4),
              Anser_deg     REAL (20, 4),
              Exsam_deg     REAL (20, 4),
              Attend_deg    REAL (20, 4),
              total         REAL (20, 4),
              part          INTEGER,
              end_part      REAL (20, 4)
          );''');

          // await db.insert("Degrees_table", {
          //   "Stu_id": 2,
          //   "Sub_id": 7,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": 20,
          //   "Anser_deg": 20,
          //   "Exsam_deg": 40,
          //   "Attend_deg": 10,
          //   "total": 20 + 20 + 40 + 10,
          //   "part": 1,
          //   "end_part": -1,
          // });
          // await db.insert("Degrees_table", {
          //   "Stu_id": 2,
          //   "Sub_id": 6,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": 15.5,
          //   "Anser_deg": 17,
          //   "Exsam_deg": 30.8,
          //   "Attend_deg": 10,
          //   "total": 15.5 + 17 + 30.8 + 10,
          //   "part": 1,
          //   "end_part": -1,
          // });
          // await db.insert("Degrees_table", {
          //   "Stu_id": 1,
          //   "Sub_id": 6,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": 17.5,
          //   "Anser_deg": 19.99,
          //   "Exsam_deg": 35.75,
          //   "Attend_deg": 10,
          //   "total": 17.5 + 19.99 + 35.75 + 10,
          //   "part": 1,
          //   "end_part": -1,
          // });
          // await db.insert("Degrees_table", {
          //   "Stu_id": 1,
          //   "Sub_id": 7,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": 17.5,
          //   "Anser_deg": 19.99,
          //   "Exsam_deg": 35.75,
          //   "Attend_deg": 10,
          //   "total": 17.5 + 19.99 + 35.75 + 10,
          //   "part": 1,
          //   "end_part": -1,
          // });
          // await db.insert("Degrees_table", {
          //   "Stu_id": 2,
          //   "Sub_id": 7,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": -1,
          //   "Anser_deg": -1,
          //   "Exsam_deg": -1,
          //   "Attend_deg": -1,
          //   "total": -1,
          //   "part": 1,
          //   "end_part": 90,
          // });
          // await db.insert("Degrees_table", {
          //   "Stu_id": 2,
          //   "Sub_id": 6,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": -1,
          //   "Anser_deg": -1,
          //   "Exsam_deg": -1,
          //   "Attend_deg": -1,
          //   "total": -1,
          //   "part": 1,
          //   "end_part": 80,
          // });
          // await db.insert("Degrees_table", {
          //   "Stu_id": 1,
          //   "Sub_id": 6,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": -1,
          //   "Anser_deg": -1,
          //   "Exsam_deg": -1,
          //   "Attend_deg": -1,
          //   "total": -1,
          //   "part": 1,
          //   "end_part": 100,
          // });
          // await db.insert("Degrees_table", {
          //   "Stu_id": 1,
          //   "Sub_id": 7,
          //   "Class_id": 1,
          //   "month": "2025/12/39",
          //   "Homework_deg": -1,
          //   "Anser_deg": -1,
          //   "Exsam_deg": -1,
          //   "Attend_deg": -1,
          //   "total": -1,
          //   "part": 1,
          //   "end_part": 99,
          // });

          // جدول  الرسائل
          await db.execute('''
          CREATE TABLE Message_table (
              Msg_id    INTEGER PRIMARY KEY,
              Msg_text  TEXT,
              from_user      TEXT ,
              to_user        TEXT ,
              Msg_type    INTEGER,
              date         TEXT
          );''');

          // جدول تتبع الحذف للمزامنة
          await db.execute('''
          CREATE TABLE deleted_sync (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              table_name TEXT,
              server_id INTEGER
          );''');

          // تجريبي
          await db.execute('''
    CREATE TABLE school (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      address TEXT,
      phone TEXT,
      principal TEXT
    )
  ''');
          // List<Map<String, Object?>> stu = await db.rawQuery(
          //   """SELECT Students.*, Class_name
          //  FROM  Classes, Students
          //  WHERE Students.Class_id = Classes.Class_id""",
          // );

          // var batch = db.batch();

          // for (Map<dynamic, dynamic> s in stu) {
          //   batch.insert("user", {
          //     "user_id": "s_${s["Stu_id"]}",
          //     "user_name": s["Stu_name"],
          //     "state": s["state"],
          //     "password": s["phone"],
          //   });
          // }

          // List<Map<String, Object?>> teach = await db.query(
          //   "Teachers",
          // );
          // for (Map<dynamic, dynamic> th in teach) {
          //   batch.insert("user", {
          //     "user_id": "t_${th["Teach_id"]}",
          //     "user_name": th["Teach_name"],
          //     "state": th["state"],
          //     "password": th["phone"],
          //   });
          // }

          // await batch.commit(noResult: true);
        },
        onOpen: (db) {
          print('open');
        },
      );
    } catch (e, s) {
      print("DATABASE ERROR:");
      print(e);
      print(s);
    }

    return db!;
  }
}
