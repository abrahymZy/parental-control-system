import 'package:flutter/material.dart';
import 'package:final_project/Login.dart';
import 'package:final_project/Models/user.dart';
import 'package:final_project/service/sync_dialog.dart';
import 'package:final_project/service/sync_service.dart';

class AppStartupScreen extends StatefulWidget {
  const AppStartupScreen({super.key});

  @override
  State<AppStartupScreen> createState() => _AppStartupScreenState();
}


class _AppStartupScreenState extends State<AppStartupScreen> {
  bool _isSyncing = false;
  bool _hasError = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndStartSync();
    });
  }

  Future<void> _checkAndStartSync() async {
    final bool isEmpty = await User.isEmpty();
    if (isEmpty) {
      _runSync();
    } else {
      _navigateToLogin();
    }
  }

  Future<void> _runSync() async {
    if (!mounted) return;
    setState(() {
      _isSyncing = true;
      _hasError = false;
      _errorMessage = "";
    });

    SyncService.isFirst = true;

    await SyncDialog.show(context);

    final bool isEmpty = await User.isEmpty();
    if (isEmpty) {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _hasError = true;
          _errorMessage = "فشلت المزامنة الأولى. يرجى التحقق من اتصالك بالإنترنت والمحاولة مجدداً.";
        });
      }
    } else {
      _navigateToLogin();
    }
  }

  void _navigateToLogin() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
          settings: const RouteSettings(name: '/'),
        ),
      );
      SyncService.startPeriodicSync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final Color primaryColor = isDark ? const Color(0xFF818CF8) : const Color(0xFF6366F1);
    final Color accentColor = isDark ? const Color(0xFF34D399) : const Color(0xFF8B5CF6);
    final Color textColor = isDark ? Colors.white : const Color(0xFF1E293B);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            // Background with modern gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primaryColor.withOpacity(isDark ? 0.05 : 0.1),
                    accentColor.withOpacity(isDark ? 0.02 : 0.05),
                  ],
                ),
              ),
            ),
            // Background glow circles
            Positioned(
              top: -100,
              right: -50,
              child: CircleAvatar(
                radius: 150,
                backgroundColor: primaryColor.withOpacity(0.08),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -30,
              child: CircleAvatar(
                radius: 150,
                backgroundColor: primaryColor.withOpacity(0.08),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Glowing icon container
                      Container(
                        height: 120,
                        width: 120,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(36),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.2),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.cloud_sync_rounded,
                          size: 60,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'التهيئة الأولى للتطبيق',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          _hasError 
                              ? _errorMessage
                              : 'يرجى الانتظار بينما نقوم بمزامنة البيانات الأساسية للمرة الأولى لتشغيل التطبيق بشكل صحيح.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: _hasError ? Colors.redAccent : (isDark ? Colors.grey[400] : Colors.grey[600]),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),

                      if (_isSyncing) ...[
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'جاري الاتصال بالخادم والتهيئة...',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[500],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ] else if (_hasError) ...[
                        Container(
                          width: double.infinity,
                          height: 55,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(colors: [primaryColor, accentColor]),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: _checkAndStartSync,
                            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                            label: const Text(
                              'إعادة محاولة المزامنة',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                        ),
                      ],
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
}
