import 'package:flutter/material.dart';
import '../Models/current_user.dart';
import '../Models/user.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isOldPasswordHidden = true;
  bool _isNewPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;

  final Color primaryColor = const Color(0xFF6366F1); // Indigo عصرية
  final Color accentColor = const Color(0xFF8B5CF6); // Violet

  void _changePassword() async {
    final oldPassword = _oldPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      _showCustomSnackBar("يرجى ملء جميع الحقول", Colors.orange);
      return;
    }

    if (LoggedUser.user?.password != oldPassword) {
      _showCustomSnackBar("كلمة المرور الحالية غير صحيحة", Colors.redAccent);
      return;
    }

    if (newPassword != confirmPassword) {
      _showCustomSnackBar("كلمتا المرور غير متطابقتين", Colors.redAccent);
      return;
    }

    if (newPassword.length < 4) {
      _showCustomSnackBar("كلمة المرور قصيرة جداً", Colors.orange);
      return;
    }

    // Update in DB
    try {
      if (LoggedUser.user != null) {
        await User.updatePassword(LoggedUser.user!.userId, newPassword);
        
        // Update locally
        LoggedUser.user!.password = newPassword;
        if (LoggedUser.userType != null) {
          await LoggedUser.saveUserLocally(LoggedUser.user!, LoggedUser.userType!);
        }

        _showCustomSnackBar("تم تغيير كلمة المرور بنجاح", Colors.green);
        Navigator.pop(context);
      }
    } catch (e) {
      // قد تفشل إذا كانت كلمة المرور موجودة مسبقا لأن العمود unique
      _showCustomSnackBar("حدث خطأ أثناء تغيير كلمة المرور أو كلمة المرور مستخدمة مسبقاً", Colors.redAccent);
    }
  }

  void _showCustomSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('تغيير كلمة المرور'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Icon(Icons.lock_reset_rounded, size: 80, color: primaryColor),
              const SizedBox(height: 20),
              const Text(
                'قم بتعيين كلمة مرور قوية وجديدة لحسابك',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              _buildTextField(
                controller: _oldPasswordController,
                label: 'كلمة المرور الحالية',
                icon: Icons.lock_outline,
                isHidden: _isOldPasswordHidden,
                onToggleVisibility: () => setState(() => _isOldPasswordHidden = !_isOldPasswordHidden),
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _newPasswordController,
                label: 'كلمة المرور الجديدة',
                icon: Icons.lock,
                isHidden: _isNewPasswordHidden,
                onToggleVisibility: () => setState(() => _isNewPasswordHidden = !_isNewPasswordHidden),
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _confirmPasswordController,
                label: 'تأكيد كلمة المرور الجديدة',
                icon: Icons.lock_clock,
                isHidden: _isConfirmPasswordHidden,
                onToggleVisibility: () => setState(() => _isConfirmPasswordHidden = !_isConfirmPasswordHidden),
              ),
              const SizedBox(height: 40),
              Container(
                height: 55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(colors: [primaryColor, accentColor]),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _changePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'تحديث كلمة المرور',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isHidden,
    required VoidCallback onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: isHidden,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryColor),
        suffixIcon: IconButton(
          icon: Icon(
            isHidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: Colors.grey,
          ),
          onPressed: onToggleVisibility,
        ),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
      ),
    );
  }
}
