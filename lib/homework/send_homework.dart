import '../service/sync_service.dart';
import '../Models/current_user.dart';
import '../Models/lessons.dart';
import '../Models/subject.dart';
import '../Models/homeworks.dart';
import 'package:flutter/material.dart';

class SendHomeWork1 extends StatefulWidget {
  final int? classId;
  final String? className;
  final String? groupName;
  const SendHomeWork1({Key? key, this.classId, this.className, this.groupName})
    : super(key: key);

  @override
  State<SendHomeWork1> createState() => _SendHomeWork1State();
}

class _SendHomeWork1State extends State<SendHomeWork1> {
  String selectedSubjectHint = 'اختر المادة ';
  int? selectedSubjectId;
  int? selectedLessonId;

  List<HomeWorks> allHomeworks = [];
  List<HomeWorks> displayedHomeworks = [];

  List<Subject> subjects = [];
  List<Lessons> allLessons = [];
  List<Lessons> dropdownLessons = [];

  TextEditingController homeText = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    allLessons = await Lessons.getAllLessons();

    subjects = (LoggedUser.userType != "teacher")
        ? await Subject.getAllSubjects()
        : await Subject.getSubjectsByTeachertId(
            int.parse(LoggedUser.user!.userId.substring(2)),
          );

    if (widget.classId != null) {
      allHomeworks = (LoggedUser.userType != "teacher")
          ? await HomeWorks.getAllHomeWorByClaas(widget.classId!)
          : await HomeWorks.getHomeWorkForTeacher(
              int.parse(LoggedUser.user!.userId.substring(2)),
            );
    } else {
      allHomeworks = (LoggedUser.userType != "teacher")
          ? await HomeWorks.getAllHomeWork()
          : await HomeWorks.getHomeWorkForTeacher(
              int.parse(LoggedUser.user!.userId.substring(2)),
            );
    }
    displayedHomeworks = List.from(allHomeworks);
    await _loadDropdownLessons(selectedSubjectId);
    if (mounted) setState(() {});
  }

  Future<void> _loadDropdownLessons(int? subjectId) async {
    if (subjectId != null && widget.classId != null) {
      dropdownLessons = (LoggedUser.userType != "teacher")
          ? await Lessons.getAllLessonsByClassAndBySubject(
              widget.classId!,
              subjectId,
            )
          : await Lessons.getAllLessonsByClassAndBySubjectAndByTeacher(
              widget.classId!,
              subjectId,
              int.parse(LoggedUser.user!.userId.substring(2)),
            );
    } else {
      dropdownLessons = [];
    }
  }

  void _filterHomeworksBySubject(int? subjectId) {
    if (subjectId == null) {
      displayedHomeworks = List.from(allHomeworks);
    } else {
      displayedHomeworks = allHomeworks
          .where((hw) => hw.subId == subjectId)
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    Lessons nullLesson = Lessons(
      lessId: 0,
      lecId: 0,
      classId: 0,
      className: "لايوجد",
      subId: 0,
      subName: "لايوجد",
      lessonTitel: "لا يوجد",
      lessonText: "لايوجد",
      dateLess: "00:00:00",
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(title: const Text("إرسال الواجبات")),
        body: Column(
          children: [
            /// Header Info & Subject Filter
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
                        Icons.class_rounded,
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
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: "تصفية حسب المادة",
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    value: selectedSubjectId,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('جميع المواد'),
                      ),
                      ...subjects.map(
                        (subject) => DropdownMenuItem(
                          value: subject.subId,
                          child: Text(subject.subName),
                        ),
                      ),
                    ],
                    onChanged: (value) async {
                      selectedSubjectId = value;
                      selectedLessonId = null;
                      await _loadDropdownLessons(value);
                      _filterHomeworksBySubject(value);
                      setState(() {});
                    },
                  ),
                ],
              ),
            ),

            /// Homework Timeline
            Expanded(
              child: displayedHomeworks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_edu_rounded,
                            size: 48,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "لا يوجد واجبات مرسلة بعد",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: displayedHomeworks.length,
                      itemBuilder: (context, index) {
                        final hw = displayedHomeworks[index];
                        final dateParts = hw.dateHw.split("|");
                        return _buildHomeworkMessage(
                          title: (allLessons
                              .firstWhere(
                                (l) => l.lecId == hw.lecId,
                                orElse: () => nullLesson,
                              )
                              .lessonTitel),
                          text: hw.homeworkText,
                          date: dateParts.isNotEmpty ? dateParts[0] : "",
                          time: dateParts.length > 1 ? dateParts[1] : "",
                        );
                      },
                    ),
            ),

            /// New Homework Form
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
                  if (selectedSubjectId != null) ...[
                    DropdownButtonFormField<int>(
                      value: selectedLessonId,
                      hint: const Text('اختر الدرس'),
                      items: dropdownLessons
                          .map(
                            (lesson) => DropdownMenuItem(
                              value: lesson.lessId,
                              child: Text(lesson.lessonTitel),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => selectedLessonId = value),
                      decoration: const InputDecoration(
                        labelText: "الدرس المرتبط",
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: homeText,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: "اكتب تفاصيل الواجب هنا...",
                      suffixIcon: IconButton(
                        onPressed: _sendHomework,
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

  Future<void> _sendHomework() async {
    if (selectedLessonId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار المادة والدرس أولاً')),
      );
      return;
    }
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
    if (homeText.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى إدخال محتوى الواجب')));
      return;
    }

    final lessonsWithId = dropdownLessons.where((l) => l.lessId == selectedLessonId);
    if (lessonsWithId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الدرس المحدد غير صالح')),
      );
      return;
    }
    final selectedLesson = lessonsWithId.first;

    await HomeWorks.insertHomeWork(
      selectedLesson.lecId,
      homeText.text,
      DateTime.now().toIso8601String(),
      widget.classId!,
    );

    selectedLessonId = null;
    await _loadInitialData();
    _filterHomeworksBySubject(selectedSubjectId);
    homeText.clear();
    if (mounted) setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("تم إرسال الواجب بنجاح"),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _buildHomeworkMessage({
    required String title,
    required String text,
    required String date,
    required String time,
  }) {
    title = "";
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            date,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
            ),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                text,
                style: const TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  time,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
