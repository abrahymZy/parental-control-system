import 'package:final_project/Models/current_user.dart';
import 'package:flutter/material.dart';
import '../Login.dart';
import '../service/about_page.dart';
import '../service/theme_service.dart';
import '../service/sync_dialog.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text('لوحة تحكم المسؤول'),
          actions: [
            IconButton(
              onPressed: () => SyncDialog.show(context),
              icon: const Icon(Icons.sync_rounded),
              tooltip: 'مزامنة البيانات',
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SchoolDisplayPage(isAdminMode: true),
                  ),
                );
              },
              icon: const Icon(Icons.info_outline),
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
                        child: Icon(Icons.admin_panel_settings, size: 30, color: Theme.of(context).colorScheme.primary),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        LoggedUser.user?.userName ?? 'المسؤول',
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
                child: Row(
                  children: [
                    Text(
                      'المظهر العام',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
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
              Text(
                'مرحباً بك، ${LoggedUser.user?.userName ?? 'أستاذ'}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'إليك ملخص سريع لإدارة النظام والطلاب',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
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
                    icon: Icons.people_alt_rounded,
                    label: 'عرض الطلاب',
                    route: 'ShowStu',
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFF10B981),
                    icon: Icons.badge_rounded,
                    label: 'عرض الإدارة',
                    route: 'ShowStaff',
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFFF59E0B),
                    icon: Icons.class_rounded,
                    label: 'عرض الصفوف',
                    route: 'ShowClasses',
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFFEC4899),
                    icon: Icons.grade_rounded,
                    label: 'رصد الدرجات',
                    route: 'show_stu_dgree',
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFFEF4444),
                    icon: Icons.notifications_active_rounded,
                    label: 'الإشعارات',
                    route: 'send_sng_1',
                  ),
                  _createModernCard(
                    context,
                    color: const Color(0xFF8B5CF6),
                    icon: Icons.chat_bubble_rounded,
                    label: 'الدردشة',
                    route: 'ChatListPage',
                  ),
                ],
              ),
            ],
          ),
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
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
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
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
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
