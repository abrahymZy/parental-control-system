import '../Models/lessons.dart';
import '../Models/student.dart';
import '../Models/current_user.dart';
import 'package:flutter/material.dart';
import '../Models/homeworks.dart';

class Show_homework extends StatefulWidget {
  final int? classId;
  final String? className;

  const Show_homework({Key? key, this.classId, this.className}) : super(key: key);
  @override
  State<Show_homework> createState() => _Show_homeworkState();
}

class _Show_homeworkState extends State<Show_homework> {
  List<HomeWorks> homworkList = [];
  List<Lessons> lessonsList = [];
  List<HomeWorks> filteredHomwork = [];
  TextEditingController searchController = TextEditingController();

  void getData() async {
    lessonsList = await Lessons.getAllLessons();
    if (LoggedUser.userType == "student" && LoggedUser.user != null) {
      int stuId = int.parse(LoggedUser.user!.userId.replaceAll('s_', ''));
      var stu = await Student.getStudentById(stuId);
      if (stu != null) {
        homworkList = await HomeWorks.getAllHomeWorByClaas(stu.classId);
      }
    } else {
      homworkList = await HomeWorks.getAllHomeWork();
    }
    filteredHomwork = homworkList;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  void searchHomework(String value) {
    setState(() {
      filteredHomwork = homworkList.where((homwork) {
        return homwork.subName.toString().toLowerCase().contains(value.toLowerCase()) ||
            homwork.homeworkText.toString().toLowerCase().contains(value.toLowerCase()) ||
            homwork.dateHw.toString().contains(value);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text("استعراض الواجبات"),
        ),
        body: Column(
          children: [
            /// Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextField(
                controller: searchController,
                onChanged: searchHomework,
                decoration: InputDecoration(
                  hintText: 'ابحث بالمادة، العنوان أو التاريخ...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            searchController.clear();
                            searchHomework('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            /// Homework List
            Expanded(
              child: filteredHomwork.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_edu_rounded, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          const Text('لا توجد واجبات مطابقة', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredHomwork.length,
                      itemBuilder: (context, index) {
                        final homework = filteredHomwork[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(color: Colors.black.withOpacity(0.05)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// Homework Header
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.book_rounded,
                                        color: Theme.of(context).colorScheme.primary,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            homework.subName,
                                            style: TextStyle(
                                              color: Theme.of(context).colorScheme.primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),

                              /// Homework Content
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lessonsList.where((lesson) => lesson.lecId == homework.lecId).first.lessonTitel,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF475569),
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      homework.homeworkText,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF475569),
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey),
                                            const SizedBox(width: 6),
                                            Text(
                                              homework.dateHw,
                                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                        TextButton.icon(
                                          onPressed: () {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('سيتم تفعيل عرض المرفقات قريباً')),
                                            );
                                          },
                                          icon: const Icon(Icons.attachment_rounded, size: 16),
                                          label: const Text('المرفقات', style: TextStyle(fontSize: 12)),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 12),
                                            minimumSize: Size.zero,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
}
