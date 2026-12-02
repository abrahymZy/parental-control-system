import 'package:final_project/Models/current_user.dart';
import 'package:final_project/Models/degrees.dart';
import 'package:final_project/Models/student.dart';
import 'package:final_project/Models/subject.dart';
import 'package:flutter/material.dart';

import '../service/sync_service.dart';

class ShowStuDgree extends StatefulWidget {
  final int? classId;

  const ShowStuDgree({super.key, this.classId});

  @override
  State<ShowStuDgree> createState() => _ShowStuDgreeState();
}

class _ShowStuDgreeState extends State<ShowStuDgree> {
  List<Student> students = [];
  List<Student> filteredStudents = [];
  TextEditingController searchController = TextEditingController();

  void getData() async {
    if (widget.classId != null) {
      students = await Student.getAllStudentByClass(widget.classId!);
    } else if (LoggedUser.userType == "teacher" && LoggedUser.user != null) {
      int teacherId = int.parse(LoggedUser.user!.userId.replaceAll('t_', ''));
      students = await Student.getStudentsForTeacher(teacherId);
    } else {
      students = await Student.getAllStudent();
    }
    filteredStudents = students;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  void searchStudent(String value) {
    setState(() {
      filteredStudents = students.where((student) {
        return student.stuId.toString().contains(value) ||
            student.stuName.toString().toLowerCase().contains(
              value.toLowerCase(),
            );
      }).toList();
    });
  }

  void selectExcelFile() async {
    String? selectedMode;
    List<Subject> subjects = await Subject.getAllSubjects();
    int? selectedSub;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'استيراد من إكسل',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  value: selectedMode,
                  hint: const Text('إختر نوع الإضافة'),
                  items: const [
                    DropdownMenuItem(value: "all", child: Text("جميع المواد")),
                    DropdownMenuItem(value: "one", child: Text("مادة واحدة")),
                  ],
                  onChanged: (value) {
                    setModalState(() {
                      selectedMode = value;
                    });
                  },
                ),
                if (selectedMode == "one") ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: selectedSub,
                    hint: const Text('إختر المادة'),
                    items: subjects
                        .map(
                          (sub) => DropdownMenuItem(
                            value: sub.subId,
                            child: Text(sub.subName),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selectedSub = value;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.amber.shade800),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'ملاحظة: تأكد من أن ملف الإكسل بنفس التنسيق المعتمد وترتيب الأعمدة الصحيح.',
                          style: TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    if (selectedMode == "all" ||
                        (selectedMode == "one" && selectedSub != null)) {
                      if (selectedMode == "all") {
                        // Degrees.importExcelToDatabase(1, widget.classId!);
                      } else {
                        if (!await SyncService.isConnected()) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'لا يوجد اتصال بالإنترنت أو السيرفر. يرجى التحقق من الاتصال.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        Degrees.importExcelToDatabase(
                          selectedSub!,
                          widget.classId!,
                        );
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    'تأكيد الاستيراد',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text('رصد درجات الطلاب'),
          actions: [
            TextButton.icon(
              onPressed: selectExcelFile,
              icon: const Icon(Icons.table_view_rounded, size: 20),
              label: const Text('إكسل'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextField(
                controller: searchController,
                onChanged: searchStudent,
                decoration: const InputDecoration(
                  hintText: 'ابحث عن طالب...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: filteredStudents.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_search_rounded,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'لا يوجد طلاب مطابقين للبحث',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredStudents.length,
                      itemBuilder: (context, index) {
                        final student = filteredStudents[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.black.withOpacity(0.05),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      student.stuName.isNotEmpty
                                          ? student.stuName[0]
                                          : '?',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        student.stuName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        'رقم: ${student.stuId} • ${student.className}',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    _buildSmallButton(
                                      context,
                                      label: 'رصد',
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      icon: Icons.add_chart_rounded,
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          'Add_dgree',
                                          arguments: student,
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    _buildSmallButton(
                                      context,
                                      label: 'عرض',
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                      icon: Icons.visibility_rounded,
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          'Show_dgree',
                                          arguments: student.stuId,
                                        );
                                      },
                                    ),
                                  ],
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

  Widget _buildSmallButton(
    BuildContext context, {
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
