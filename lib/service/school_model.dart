import 'dbhelber.dart';

class School {
  final int? id;
  final String name;
  final String address;
  final String phone;
  final String principal;

  School({
    this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.principal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'principal': principal,
    };
  }

  factory School.fromMap(Map<String, dynamic> map) {
    return School(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      phone: map['phone'],
      principal: map['principal'],
    );
  }

  static Future<void> insertOrUpdateSchool(School school) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    final existing = await Dbhelber.db!.query('school');

    if (existing.isEmpty) {
      await Dbhelber.db!.insert('school', school.toMap());
    } else {
      await Dbhelber.db!.update(
        'school',
        school.toMap(),
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  static Future<School?> getSchool() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    final maps = await Dbhelber.db!.query('school');

    if (maps.isNotEmpty) {
      return School.fromMap(maps.first);
    } else {
      return null;
    }
  }

  static Future<int> countStudent() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    dynamic count = await Dbhelber.db!.rawQuery(
      "SELECT count(*) c from Students",
    );

    return count[0]["c"];
  }
  static Future<int> countTeachers() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    dynamic count = await Dbhelber.db!.rawQuery(
      "SELECT count(*) c from Teachers",
    );

    return count[0]["c"];
  }
  static Future<int> countClasses() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    dynamic count = await Dbhelber.db!.rawQuery(
      "SELECT count(*) c from Classes",
    );

    return count[0]["c"];
  }
}
