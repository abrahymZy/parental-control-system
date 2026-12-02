import '../service/sync_service.dart';
import 'dart:io';
import 'dart:typed_data';

import 'package:final_project/Models/current_user.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../Models/subject.dart';
import '../Models/teacher.dart';
import '../Models/lecture.dart';
import '../Models/lessons.dart';

class SendLesson extends StatefulWidget {
  final int? classId;
  final String? className;
  final String? groupName;

  const SendLesson({super.key, this.classId, this.className, this.groupName});

  @override
  State<SendLesson> createState() => _SendLessonState();
}

class _SendLessonState extends State<SendLesson> {
  int? selectedSubjectId;
  int? selectedTeacherId;

  Uint8List? attachmentBlob;
  String? attachmentName;

  List<Lessons> allLessons = [];
  List<Lessons> displayedLessons = [];

  List<Subject> subjects = [];
  List<Teacher> teachers = [];

  TextEditingController lessonTitle = TextEditingController();
  TextEditingController lessonText = TextEditingController();

  @override
  void initState() {
    super.initState();
    getData();
  }

  void getData() async {
    if (widget.classId != null) {
      allLessons = (LoggedUser.userType != "teacher")
          ? await Lessons.getAllLessonsByClass(widget.classId!)
          : await Lessons.getLessonsForTeacher(
              int.parse(LoggedUser.user!.userId.substring(2)),
            );
    } else {
      allLessons = (LoggedUser.userType != "teacher")
          ? await Lessons.getAllLessons()
          : await Lessons.getLessonsForTeacher(
              int.parse(LoggedUser.user!.userId.substring(2)),
            );
    }
    subjects = (LoggedUser.userType != "teacher")
        ? await Subject.getAllSubjects()
        : await Subject.getSubjectsByTeachertId(
            int.parse(LoggedUser.user!.userId.substring(2)),
          );
    teachers = (LoggedUser.userType != "teacher")
        ? await Teacher.getAllTeachers()
        : [
            Teacher.fromMap({
              "Teach_id": int.parse(LoggedUser.user!.userId.substring(2)),
              "Teach_name": LoggedUser.user!.userName,
              "state": LoggedUser.user!.state,
              "phone": LoggedUser.user!.password,
            }),
          ];

    displayedLessons = allLessons
        .where(
          (lesson) =>
              selectedSubjectId == null || lesson.subId == selectedSubjectId,
        )
        .toList();

    if (mounted) setState(() {});
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      attachmentBlob = await File(image.path).readAsBytes();
      attachmentName = image.name;
      setState(() {});
    }
  }

  Future<void> pickPDF() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      final file = result.files.single;
      attachmentBlob = await File(file.path!).readAsBytes();
      attachmentName = file.name;
      setState(() {});
    }
  }

  String detectFileType(Uint8List bytes) {
    if (bytes.length >= 4) {
      if (bytes[0] == 37 && bytes[1] == 80 && bytes[2] == 68 && bytes[3] == 70)
        return "pdf";
      if (bytes.length >= 8 &&
          bytes[0] == 137 &&
          bytes[1] == 80 &&
          bytes[2] == 78 &&
          bytes[3] == 71)
        return "image";
      if (bytes[0] == 255 && bytes[1] == 216 && bytes[2] == 255) return "image";
    }
    return "unknown";
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(title: const Text("إرسال الدروس")),
        body: Column(
          children: [
            /// Header & Filters
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.school_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "الصف: ${widget.className} / ${widget.groupName}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: selectedSubjectId,
                          decoration: const InputDecoration(
                            labelText: "المادة",
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          items: subjects
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.subId,
                                  child: Text(s.subName),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            setState(() {
                              selectedSubjectId = v;
                              getData();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: selectedTeacherId,
                          decoration: const InputDecoration(
                            labelText: "المدرس",
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          items: teachers
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t.teach_Id,
                                  child: Text(t.teach_Name),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => selectedTeacherId = v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /// Lessons List
            Expanded(
              child: displayedLessons.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_stories_rounded,
                            size: 48,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "لا يوجد دروس مرسلة",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: displayedLessons.length,
                      itemBuilder: (context, index) {
                        final lesson = displayedLessons[index];
                        final type = lesson.attachment != null
                            ? detectFileType(lesson.attachment!)
                            : "unknown";
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.black.withOpacity(0.05),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            title: Text(
                              lesson.lessonTitel,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  lesson.lessonText,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  lesson.dateLess,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            trailing: lesson.attachment != null
                                ? IconButton(
                                    icon: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary.withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        type == "image"
                                            ? Icons.image_rounded
                                            : (type == "pdf"
                                                  ? Icons.picture_as_pdf_rounded
                                                  : Icons
                                                        .insert_drive_file_rounded),
                                        size: 20,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    ),
                                    onPressed: () async {
                                      if (type == "image") {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            content: Image.memory(
                                              lesson.attachment!,
                                            ),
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
                                : null,
                          ),
                        );
                      },
                    ),
            ),

            /// New Lesson Form
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (attachmentName != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.attachment_rounded,
                            size: 18,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              attachmentName!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() {
                              attachmentBlob = null;
                              attachmentName = null;
                            }),
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  TextField(
                    controller: lessonTitle,
                    decoration: const InputDecoration(
                      hintText: "عنوان الدرس الجديد...",
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: lessonText,
                    decoration: InputDecoration(
                      hintText: "تفاصيل وشرح الدرس...",
                      prefixIcon: IconButton(
                        icon: const Icon(Icons.attach_file_rounded),
                        onPressed: () => _showAttachmentPicker(context),
                      ),
                      suffixIcon: IconButton(
                        onPressed: _sendLesson,
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAttachmentPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.image_rounded, color: Colors.green),
              title: const Text("اختيار صورة من المعرض"),
              onTap: () {
                Navigator.pop(context);
                pickImage();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.picture_as_pdf_rounded,
                color: Colors.red,
              ),
              title: const Text("اختيار ملف PDF"),
              onTap: () {
                Navigator.pop(context);
                pickPDF();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendLesson() async {
    if (lessonTitle.text.isNotEmpty &&
        lessonText.text.isNotEmpty &&
        selectedSubjectId != null &&
        selectedTeacherId != null) {
      if (!await SyncService.isConnected()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'لا يوجد اتصال بالإنترنت. يرجى المحاولة بعد الإتصال بالإنترنت.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
      await Lecture.insertLecture(
        widget.classId!,
        selectedTeacherId!,
        selectedSubjectId!,
      );
      var lecId = await SyncService.getMaxLecId();
      await Lessons.insertLesson(
        lecId,
        lessonTitle.text,
        attachmentBlob,
        lessonText.text,
        DateTime.now().toIso8601String(),
      );
      if (mounted) {
        await SyncService.syncLessonsSafe();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("تم إرسال الدرس بنجاح"),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          lessonTitle.clear();
          lessonText.clear();
          attachmentBlob = null;
          attachmentName = null;
          getData();
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("يرجى إكمال جميع البيانات واختيار المادة والمدرس"),
        ),
      );
    }
  }
}
