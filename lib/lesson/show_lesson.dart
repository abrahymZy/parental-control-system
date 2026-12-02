import 'dart:io';
import 'dart:typed_data';
import '../Models/current_user.dart';
import 'package:flutter/material.dart';
import '../Models/lessons.dart';
import '../Models/student.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class ShowLesson extends StatefulWidget {
  const ShowLesson({Key? key}) : super(key: key);
  @override
  State<ShowLesson> createState() => _ShowLessonState();
}

class _ShowLessonState extends State<ShowLesson> {
  List<Lessons> lessonList = [];
  List<Lessons> filteredLessons = [];
  TextEditingController searchController = TextEditingController();

  String detectFileType(Uint8List bytes) {
    if (bytes.length >= 4) {
      if (bytes[0] == 37 && bytes[1] == 80 && bytes[2] == 68 && bytes[3] == 70) {
        return "pdf";
      }
      if (bytes.length >= 8 &&
          bytes[0] == 137 &&
          bytes[1] == 80 &&
          bytes[2] == 78 &&
          bytes[3] == 71) {
        return "image";
      }
      if (bytes[0] == 255 && bytes[1] == 216 && bytes[2] == 255) {
        return "image";
      }
    }
    return "unknown";
  }

  void getData() async {
     if (LoggedUser.userType == "student" && LoggedUser.user != null) {
      int stuId = int.parse(LoggedUser.user!.userId.replaceAll('s_', ''));
      var stu = await Student.getStudentById(stuId);
      if (stu != null) {
        lessonList = await Lessons.getAllLessonsByClass(stu.classId);
      }
    } else {
      lessonList = await Lessons.getAllLessons();
    }
    filteredLessons = lessonList;
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  void searchLesson(String value) {
    setState(() {
      filteredLessons = lessonList.where((lesson) {
        return lesson.subName.toString().toLowerCase().contains(value.toLowerCase()) ||
            lesson.lessonTitel.toString().toLowerCase().contains(value.toLowerCase()) ||
            lesson.lessonText.toString().toLowerCase().contains(value.toLowerCase()) ||
            lesson.dateLess.toString().contains(value);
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
          title: const Text('الدروس والمحاضرات'),
        ),
        body: Column(
          children: [
            /// Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextField(
                controller: searchController,
                onChanged: searchLesson,
                decoration: InputDecoration(
                  hintText: 'ابحث عن درس أو مادة...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            searchController.clear();
                            searchLesson('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            /// Lessons List
            Expanded(
              child: filteredLessons.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_stories_rounded, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          const Text('لا توجد دروس مطابقة', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredLessons.length,
                      itemBuilder: (context, index) {
                        final lesson = filteredLessons[index];
                        final type = lesson.attachment != null
                            ? detectFileType(lesson.attachment!)
                            : "unknown";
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
                              /// Lesson Header
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.indigo.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.menu_book_rounded,
                                        color: Colors.indigo.shade400,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            lesson.subName,
                                            style: TextStyle(
                                              color: Colors.indigo.shade400,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            lesson.lessonTitel,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),

                              /// Lesson Content
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lesson.lessonText,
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
                                            const Icon(Icons.event_note_rounded, size: 14, color: Colors.grey),
                                            const SizedBox(width: 6),
                                            Text(
                                              lesson.dateLess,
                                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                        lesson.attachment != null
                                            ? IconButton(
                                                icon: Container(
                                                  padding: const EdgeInsets.all(8),
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    type == "image"
                                                        ? Icons.image_rounded
                                                        : (type == "pdf" ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_rounded),
                                                    size: 20,
                                                    color: Theme.of(context).colorScheme.primary,
                                                  ),
                                                ),
                                                onPressed: () async {
                                                  if (type == "image") {
                                                    showDialog(
                                                      context: context,
                                                      builder: (_) => AlertDialog(
                                                        content: Image.memory(lesson.attachment!),
                                                      ),
                                                    );
                                                  } else if (type == "pdf") {
                                                    File tempFile = await File(
                                                      '${(await getTemporaryDirectory()).path}/${lesson.lessonTitel}.pdf',
                                                    ).writeAsBytes(lesson.attachment!);
                                                    OpenFile.open(tempFile.path);
                                                  }
                                                },
                                              )
                                            : IconButton(
                                                onPressed: () {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('لا يوجد ملف مرفق لهذا الدرس')),
                                                  );
                                                },
                                                icon: const Icon(Icons.info_outline_rounded, color: Colors.grey),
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
