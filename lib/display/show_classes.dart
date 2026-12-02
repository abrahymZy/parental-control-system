import 'package:final_project/Models/current_user.dart';
import 'package:final_project/Models/classe.dart';
import 'package:flutter/material.dart';

class ShowClasses extends StatefulWidget {
  const ShowClasses({super.key});

  @override
  State<ShowClasses> createState() => _ShowClassesState();
}

class _ShowClassesState extends State<ShowClasses> {
  List<Classe> classes = [];
  List<Classe> filteredClasses = [];
  TextEditingController searchController = TextEditingController();

  void getClasses() async {
    if (LoggedUser.userType == "teacher" && LoggedUser.user != null) {
      int teacherId = int.parse(LoggedUser.user!.userId.replaceAll('t_', ''));
      classes = await Classe.getClassesForTeacher(teacherId);
    } else {
      classes = await Classe.getAllManagment();
    }
    filteredClasses = classes;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    getClasses();
  }

  void searchClasses(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredClasses = classes;
      });
      return;
    }
    setState(() {
      filteredClasses = classes.where((c) {
        final nameLower = c.className.toString().toLowerCase();
        final idLower = c.classId.toString().toLowerCase();
        final levelLower = c.groupName.toString().toLowerCase();
        final searchLower = query.toLowerCase();

        return nameLower.contains(searchLower) ||
            idLower.contains(searchLower) ||
            levelLower.contains(searchLower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text('قائمة الصفوف الدراسية'),
          actions: [
            IconButton(
              onPressed: getClasses,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            /// Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextField(
                controller: searchController,
                onChanged: searchClasses,
                decoration: InputDecoration(
                  hintText: 'ابحث باسم الصف أو الشعبة...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            searchController.clear();
                            searchClasses('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            /// Classes List
            Expanded(
              child: filteredClasses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.class_outlined, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text('لا توجد صفوف مطابقة', style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredClasses.length,
                      itemBuilder: (context, index) {
                        final classItem = filteredClasses[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.class_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              title: Text(
                                classItem.className,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                              ),
                              subtitle: Text(
                                'الشعبة: ${classItem.groupName}',
                                style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 13),
                              ),
                              children: [
                                const Divider(height: 1, indent: 16, endIndent: 16),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _buildActionButton(
                                        context,
                                        label: 'إرسال دروس',
                                        icon: Icons.book_rounded,
                                        color: const Color(0xFF6366F1),
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            'Send_lesson',
                                            arguments: {
                                              'classId': classItem.classId,
                                              'className': classItem.className,
                                              'groupName': classItem.groupName,
                                            },
                                          );
                                        },
                                      ),
                                      _buildActionButton(
                                        context,
                                        label: 'إرسال واجبات',
                                        icon: Icons.edit_note_rounded,
                                        color: const Color(0xFF10B981),
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            'Send_homework',
                                            arguments: {
                                              'classId': classItem.classId,
                                              'className': classItem.className,
                                              'groupName': classItem.groupName,
                                            },
                                          );
                                        },
                                      ),
                                      _buildActionButton(
                                        context,
                                        label: 'رصد درجات',
                                        icon: Icons.grade_rounded,
                                        color: const Color(0xFFF59E0B),
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            'show_stu_dgree',
                                            arguments: classItem.classId,
                                          );
                                        },
                                      ),
                                      //  _buildActionButton(
                                      //   context,
                                      //   label: 'التحضير',
                                      //   icon: Icons.how_to_reg_rounded,
                                      //   color: Colors.blueGrey,
                                      //   onPressed: () {
                                      //     Navigator.pushNamed(context, "precent_stus_2");
                                      //   },
                                      // ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      backgroundColor: color.withOpacity(0.08),
      side: BorderSide(color: color.withOpacity(0.2)),
      onPressed: onPressed,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}
