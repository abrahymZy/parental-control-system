import '../service/sync_service.dart';
import '../Models/current_user.dart';
import '../Models/degrees.dart';
import '../Models/subject.dart';
import '../Models/student.dart';
import 'package:flutter/material.dart';

class AddDgree extends StatefulWidget {
  const AddDgree({super.key, required this.stu});
  final Student stu;

  @override
  State<AddDgree> createState() => AddDgreeState();
}

class AddDgreeState extends State<AddDgree> {
  final TextEditingController homeworkController = TextEditingController();
  final TextEditingController exsamController = TextEditingController();
  final TextEditingController anserController = TextEditingController();
  final TextEditingController attendController = TextEditingController();
  final TextEditingController finalController = TextEditingController();
  final TextEditingController partController = TextEditingController();

  List<Subject> subjectList = [];
  int? subId;

  // ألوان الثيم الموحد
  final Color primaryColor = const Color(0xFF6366F1);
  final Color accentColor = const Color(0xFF8B5CF6);
  final Color backgroundColor = const Color(0xFFF8FAFC);

  void getData() async {
    subjectList = (LoggedUser.userType != "teacher")
        ? await Subject.getAllSubjects()
        : await Subject.getSubjectsByTeachertId(
            int.parse(LoggedUser.user!.userId.substring(2)),
          );
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text(
            'رصد درجات الطالب',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // بطاقة معلومات الطالب
              _buildStudentHeader(),
              const SizedBox(height: 25),

              // بطاقة اختيار المادة والترم
              _buildSelectionCard(),
              const SizedBox(height: 25),

              // بطاقة إدخال الدرجات
              _buildGradesInputCard(),
              const SizedBox(height: 30),

              // زر الحفظ
              _buildSubmitButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primaryColor, accentColor]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.account_circle, size: 50, color: Colors.white),
          const SizedBox(height: 10),
          Text(
            widget.stu.stuName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "الصف: ${widget.stu.className}",
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15),
        ],
      ),
      child: Column(
        children: [
          // اختيار المادة
          DropdownButtonFormField<int>(
            value: subId,
            decoration: _inputDecoration(
              "المادة التعليمية",
              Icons.book_outlined,
            ),
            items: subjectList
                .map(
                  (d) =>
                      DropdownMenuItem(value: d.subId, child: Text(d.subName)),
                )
                .toList(),
            onChanged: (value) => setState(() => subId = value),
            hint: const Text("اختر المادة"),
          ),
          const SizedBox(height: 15),
          // اختيار الترم
          TextField(
            controller: partController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration(
              "الترم (الفصل الدراسي)",
              Icons.calendar_today_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradesInputCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.edit_note, color: Colors.grey),
              SizedBox(width: 8),
              Text(
                "تفاصيل الدرجات الشهرية",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const Divider(height: 30),
          _buildModernGradeField(
            "الواجبات",
            homeworkController,
            Icons.assignment_outlined,
          ),
          _buildModernGradeField(
            "الامتحان التحريري",
            exsamController,
            Icons.border_color_outlined,
          ),
          _buildModernGradeField(
            "الامتحان الشفوي",
            anserController,
            Icons.record_voice_over_outlined,
          ),
          _buildModernGradeField(
            "المواظبة والحضور",
            attendController,
            Icons.person_search_outlined,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(),
          ),
          _buildModernGradeField(
            "الدرجة النهائية (إن وجد)",
            finalController,
            Icons.workspace_premium_outlined,
            isFinal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildModernGradeField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isFinal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: isFinal ? Colors.orange : primaryColor),
          filled: true,
          fillColor: isFinal
              ? Colors.orange.withOpacity(0.05)
              : backgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryColor),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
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
        onPressed: _submitGrades,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: const Text(
          'حفظ ورصد الدرجات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _submitGrades() async {
    if (!await SyncService.isConnected()) {
      _showSnackBar(
        'لا يوجد اتصال بالإنترنت. يرجى المحاولة بعد الإتصال بالإنترنت.',
        Colors.redAccent,
      );
      return;
    }
    if (subId == null || partController.text.isEmpty) {
      _showSnackBar("يرجى اختيار المادة والترم أولاً", Colors.orange);
      return;
    }

    // منطق الحساب والإدخال كما هو في الكود الأصلي
    try {
      if (finalController.text.isEmpty) {
        double total =
            (double.tryParse(homeworkController.text) ?? 0) +
            (double.tryParse(anserController.text) ?? 0) +
            (double.tryParse(exsamController.text) ?? 0) +
            (double.tryParse(attendController.text) ?? 0);

        Degrees.insertDegree(
          stuId: widget.stu.stuId,
          subId: subId!,
          classId: widget.stu.classId,
          month: DateTime.now().toIso8601String(),
          homeworkDeg: double.parse(homeworkController.text),
          anserDeg: double.parse(anserController.text),
          exsamDeg: double.parse(exsamController.text),
          attendDeg: double.parse(attendController.text),
          total: total,
          part: int.parse(partController.text),
          endPart: -1,
        );
      } else {
        Degrees.insertDegree(
          stuId: widget.stu.stuId,
          subId: subId!,
          classId: widget.stu.classId,
          month: DateTime.now().month.toString(),
          homeworkDeg: -1,
          anserDeg: -1,
          exsamDeg: -1,
          attendDeg: -1,
          total: -1,
          part: int.parse(partController.text),
          endPart: double.parse(finalController.text),
        );
      }
      _showSnackBar('تم رصد الدرجات بنجاح ✅', Colors.green);
      Navigator.pop(context);
      await SyncService.syncDegreesSafe();
    } catch (e) {
      _showSnackBar("تأكد من إدخال أرقام صحيحة", Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
