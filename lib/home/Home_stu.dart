import 'package:flutter/material.dart';
import '../Login.dart';
import '../Models/current_user.dart';
import '../service/theme_service.dart';
import '../service/sync_dialog.dart';


class Home_stu extends StatelessWidget {
  const Home_stu({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text('لوحة تحكم ولي الأمر'),
          actions: [
            IconButton(
              onPressed: () => SyncDialog.show(context),
              icon: const Icon(Icons.sync_rounded),
              tooltip: 'مزامنة البيانات',
            ),
            const SizedBox(width: 8),
          ],
        ),
        drawer: Drawer(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        child: Icon(Icons.family_restroom, size: 30, color: Theme.of(context).colorScheme.primary),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        LoggedUser.user?.userName ?? 'ولي الأمر',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.lock_reset_rounded, color: Colors.blueAccent),
                title: const Text('تغيير كلمة المرور', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, 'change_password');
                },
              ),
              const Spacer(),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'المظهر العام',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: ThemeService.themeModeNotifier,
                builder: (context, mode, _) {
                  return Column(
                    children: [
                      RadioListTile<ThemeMode>(
                        title: const Text('مضيء', style: TextStyle(fontSize: 14)),
                        value: ThemeMode.light,
                        groupValue: mode,
                        onChanged: (v) => ThemeService.setThemeMode(v!),
                        dense: true,
                        secondary: const Icon(Icons.light_mode_rounded, size: 20),
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('مظلم', style: TextStyle(fontSize: 14)),
                        value: ThemeMode.dark,
                        groupValue: mode,
                        onChanged: (v) => ThemeService.setThemeMode(v!),
                        dense: true,
                        secondary: const Icon(Icons.dark_mode_rounded, size: 20),
                      ),
                    ],
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                title: const Text('تسجيل الخروج', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                onTap: () async {
                  await LoggedUser.logout();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                      (Route<dynamic> route) => false,
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مرحباً بك',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      LoggedUser.user?.userName ?? 'ولي الأمر',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'تابع مستوى طفلك الأكاديمي والواجبات اليومية بكل سهولة.',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 1.1,
                children: [
                  _createModernCard(
                    context,
                    color: const Color(0xFF6366F1),
                    icon: Icons.assignment_rounded,
                    label: 'عرض الدروس',
                    route: "Show_lesson",
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFF10B981),
                    icon: Icons.history_edu_rounded,
                    label: 'عرض الواجبات',
                    route: "Show_homework",
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFFF59E0B),
                    icon: Icons.analytics_rounded,
                    label: 'عرض الدرجات',
                    route: 'Show_dgree',
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFFEF4444),
                    icon: Icons.notifications_active_rounded,
                    label: 'عرض الإشعارات',
                    route: 'show_sng',
                  ),
                ],
              ),
            ],
          ),
        ),
         floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, 'ChatListPage'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(Icons.chat_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _createModernCard(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required String label,
    required String route,
  }) {
    return InkWell(
      onTap: () {
        if (route == "Show_dgree") {
          Navigator.pushNamed(
            context,
            route,
            arguments: int.parse(LoggedUser.user!.userId.replaceAll('s_', '')),
          );
        } else {
          Navigator.pushNamed(context, route);
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Fixed some typos (Colors.whiteEms -> Colors.white.withOpacity(0.9)) in my thought but I'll fix in the write.
// Wait, I used whiteEms in the string. I'll fix that.
