import 'dart:ui';
import 'package:final_project/service/about_page.dart';
import 'package:flutter/material.dart';
import 'Models/current_user.dart';
import 'Models/user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String? change;
  bool isPasswordHidden = true;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  // ألوان مخصصة للتصميم الحديث
  final Color primaryColor = const Color(0xFF6366F1); // Indigo عصرية
  final Color accentColor = const Color(0xFF8B5CF6); // Violet
  final Color textColor = const Color(0xFF1E293B);

  Future<void> login() async {
    String name = nameController.text;
    String pass = passController.text;

    if (change == null || name.isEmpty || pass.isEmpty) {
      _showCustomSnackBar("يرجى إدخال جميع البيانات", Colors.orange);
      return;
    }

    List<User> users = await User.getAllUsers();
    User? currentUser;

    for (var user in users) {
      if (user.userName == name && user.password == pass) {
        currentUser = user;
        break;
      }
    }

    if (currentUser == null) {
      _showCustomSnackBar(
        "اسم المستخدم أو كلمة المرور غير صحيحة",
        Colors.redAccent,
      );
      return;
    }

    LoggedUser.user = currentUser;
    LoggedUser.userType = change;
    if (currentUser.state == 1) {
      if (change == "admin" && !currentUser.userId.contains("_")) {
        Navigator.pushNamed(context, "Home");
      } else if (change == "teacher" && currentUser.userId.contains("t")) {
        Navigator.pushNamed(context, "Home_teach");
      } else if (change == "student" && currentUser.userId.contains("s")) {
        Navigator.pushNamed(context, "Home_stu");
      } else {
        _showCustomSnackBar(
          "الرجى إدخال نوع المستخدم الصحيح",
          Colors.deepOrangeAccent,
        );
      }
    } else {
      _showCustomSnackBar("يرجى مراجعة إدارة المدرسة", Colors.deepOrangeAccent);
    }
  }

  void _showCustomSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            // خلفية بتمويه لوني حديث
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primaryColor.withOpacity(0.1),
                    accentColor.withOpacity(0.05),
                  ],
                ),
              ),
            ),
            // دوائر خلفية جمالية
            Positioned(
              top: -100,
              right: -50,
              child: CircleAvatar(
                radius: 150,
                backgroundColor: primaryColor.withOpacity(0.1),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -30,
              child: CircleAvatar(
                radius: 150,
                backgroundColor: primaryColor.withOpacity(0.1),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      // شعار المدرسة بتصميم "نيومورفيزم" مبسط
                      Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(
                                isDark ? 0.3 : 0.2,
                              ),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.auto_stories_rounded,
                          size: 50,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'مرحباً بك مجدداً',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'نظام الإدارة المدرسية الذكي',
                        style: TextStyle(
                          fontSize: 15,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // صندوق الإدخال بتصميم عصري (Glassmorphism look)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.1)
                                : Colors.white,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(
                                isDark ? 0.2 : 0.03,
                              ),
                              blurRadius: 40,
                              offset: const Offset(0, 20),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildDropdown(),
                            const SizedBox(height: 20),
                            _buildTextField(
                              controller: nameController,
                              label: 'اسم المستخدم',
                              icon: Icons.alternate_email_rounded,
                            ),
                            const SizedBox(height: 20),
                            _buildTextField(
                              controller: passController,
                              label: 'كلمة المرور',
                              icon: Icons.lock_outline_rounded,
                              isPassword: true,
                            ),
                            const SizedBox(height: 32),
                            _buildLoginButton(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
                      // زر "حول التطبيق" بتصميم شفاف
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                SchoolDisplayPage(isAdminMode: false),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: isDark
                              ? Colors.grey[300]
                              : Colors.grey[700],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.help_outline_rounded, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'عن المنصة التعليمية',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DropdownButtonFormField<String>(
      value: change,
      items: const [
        DropdownMenuItem(value: 'admin', child: Text('مدير النظام')),
        DropdownMenuItem(value: 'teacher', child: Text('كادر التدريس')),
        DropdownMenuItem(value: 'student', child: Text('ولي الأمر / الطالب')),
      ],
      onChanged: (v) => setState(() => change = v),
      decoration: _inputDecoration('حدد الصلاحية', Icons.shield_outlined),
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      borderRadius: BorderRadius.circular(20),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? isPasswordHidden : false,
      decoration: _inputDecoration(label, icon).copyWith(
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isPasswordHidden
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => isPasswordHidden = !isPasswordHidden),
              )
            : null,
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryColor, size: 22),
      filled: true,
      fillColor: isDark
          ? const Color(0xFF0F172A).withOpacity(0.5)
          : Colors.grey[50]!.withOpacity(0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100]!,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: primaryColor, width: 1.5),
      ),
      floatingLabelStyle: TextStyle(
        color: primaryColor,
        fontWeight: FontWeight.bold,
      ),
      labelStyle: TextStyle(
        color: isDark ? Colors.grey[400] : Colors.grey[700],
      ),
    );
  }

  Widget _buildLoginButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: [primaryColor, accentColor]),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: login,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'دخول للمنصة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
