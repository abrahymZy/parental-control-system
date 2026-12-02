import 'package:final_project/Models/current_user.dart';

import '../service/sync_service.dart';
import '../service/dbhelber.dart';

class User {
  String userId = "";
  String userName = "";
  String password = "";
  int state = 0;

  User({
    required this.userId,
    required this.userName,
    required this.password,
    required this.state,
  });

  factory User.fromMap(map) {
    return User(
      userId: map["user_id"],
      userName: map["user_name"],
      password: map["password"],
      state: map["state"],
    );
  }

  static Future<List<User>> getAllUsers() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? users = await Dbhelber.db?.query("user");
    List<User> user = [];

    for (var i = 0; i < users!.length; i++) {
      user.add(User.fromMap(users[i]));
    }
    return user;
  }

  static Future<bool> updatePassword(String userId, String newPassword) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.update(
      "user",
      {"password": newPassword},
      where: "user_id = ?",
      whereArgs: [userId],
    );

    return await SyncService.postData('Users/Update', {
      "user_id": LoggedUser.user!.userId,
      "user_name": LoggedUser.user!.userName,
      "state": LoggedUser.user!.state,
      "password": LoggedUser.user!.password,
    });
  }

  static Future<List<User>> getAdmins() async {
    List<User> all = await getAllUsers();
    return all
        .where((u) => !u.userId.startsWith('s_') && !u.userId.startsWith('t_'))
        .toList();
  }

  static Future<List<User>> getStudents() async {
    List<User> all = await getAllUsers();
    return all.where((u) => u.userId.startsWith('s_')).toList();
  }

  static Future<bool> isEmpty() async {
    List<User> all = await getAllUsers();
    return all.isEmpty;
  }
}
