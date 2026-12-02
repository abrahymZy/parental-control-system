
import 'package:shared_preferences/shared_preferences.dart';
import 'user.dart';

class LoggedUser {
  static User? user;
  static String? userType;

  // حفظ بيانات المستخدم الحالي في الجهاز
  static Future<void> saveUserLocally(User currentUser, String type) async {
    user = currentUser;
    userType = type;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('logged_userName', currentUser.userName);
    await prefs.setString('logged_password', currentUser.password);
    await prefs.setString('logged_userType', type);
  }

  // استرجاع بيانات المستخدم الأخير
  static Future<void> loadUserLocally() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? name = prefs.getString('logged_userName');
    String? pass = prefs.getString('logged_password');
    String? type = prefs.getString('logged_userType');

    if (name != null && pass != null && type != null) {
      List<User> users = await User.getAllUsers();
      for (var u in users) {
        if (u.userName == name && u.password == pass) {
          user = u;
          userType = type;
          break;
        }
      }
    }
  }

  // تسجيل الخروج ومسح البيانات
  static Future<void> logout() async {
    user = null;
    userType = null;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_userName');
    await prefs.remove('logged_password');
    await prefs.remove('logged_userType');
  }
}