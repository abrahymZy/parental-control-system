import '../service/sync_service.dart';
import 'package:final_project/Models/degrees.dart';
import 'package:flutter/material.dart';
import '../Models/subject.dart';

class EditDegree extends StatefulWidget {
  final Degrees degree;
  const EditDegree({super.key, required this.degree});

  @override
  State<EditDegree> createState() => EditDegreeState();
}

class EditDegreeState extends State<EditDegree> {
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
    subjectList = await Subject.getAllSubjects();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    homeworkController.text = widget.degree.HomeworkDeg.toString();
    exsamController.text = widget.degree.ExsamDeg.toString();
    anserController.text = widget.degree.AnserDeg.toString();
    attendController.text = widget.degree.AttendDeg.toString();
    finalController.text = widget.degree.endPart.toString();
    partController.text = widget.degree.part.toString();
    subId = widget.degree.SubId;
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
            'تعديل درجات الطالب',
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
              // بطاقة معلومات الطالب (نفس الستايل السابق)
              _buildStudentHeader(),
              const SizedBox(height: 25),

              // بطاقة اختيار المادة والترم
              _buildEditInfoCard(),
              const SizedBox(height: 25),

              // بطاقة تعديل الدرجات
              _buildGradesEditCard(),
              const SizedBox(height: 30),

              // زر الحفظ بتصميم عريض
              _buildSaveButton(),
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
          const Icon(
            Icons.edit_calendar_rounded,
            size: 50,
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          Text(
            widget.degree.stuName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "تعديل سجل: ${widget.degree.className}",
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditInfoCard() {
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
          DropdownButtonFormField<int>(
            value: subId,
            decoration: _inputDecoration("المادة", Icons.book_rounded),
            items: subjectList
                .map(
                  (d) =>
                      DropdownMenuItem(value: d.subId, child: Text(d.subName)),
                )
                .toList(),
            onChanged: (value) => setState(() => subId = value),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: partController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration(
              "الفصل الدراسي (الترم)",
              Icons.tag_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradesEditCard() {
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
          const Text(
            "الدرجات المستحقة",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          _buildGradeField(
            "الواجبات",
            homeworkController,
            Icons.assignment_outlined,
          ),
          _buildGradeField("تحريري", exsamController, Icons.edit_note_rounded),
          _buildGradeField(
            "شفوي",
            anserController,
            Icons.record_voice_over_outlined,
          ),
          _buildGradeField(
            "المواظبة",
            attendController,
            Icons.how_to_reg_rounded,
          ),
          const Divider(height: 30),
          _buildGradeField(
            "النهائي",
            finalController,
            Icons.workspace_premium_rounded,
            isFinal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildGradeField(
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

  Widget _buildSaveButton() {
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
        onPressed: _onSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: const Text(
          'حفظ التعديلات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _onSave() async {
    if (!await SyncService.isConnected()) {
      _showSnackBar(
       'لا يوجد اتصال بالإنترنت. يرجى المحاولة بعد الإتصال بالإنترنت.',
        Colors.redAccent,
      );
      return;
    }
    // التحقق من القيم
    if (subId == null) {
      _showSnackBar("يرجى اختيار المادة", Colors.orange);
      return;
    }

    double total =
        (double.tryParse(homeworkController.text) ?? 0) +
        (double.tryParse(anserController.text) ?? 0) +
        (double.tryParse(exsamController.text) ?? 0) +
        (double.tryParse(attendController.text) ?? 0);

    bool isSucss = await widget.degree.updateDegree(
      subId: subId,
      homework: double.tryParse(homeworkController.text) ?? 0,
      anser: double.tryParse(anserController.text) ?? 0,
      exsam: double.tryParse(exsamController.text) ?? 0,
      attend: double.tryParse(attendController.text) ?? 0,
      endPart: double.tryParse(finalController.text) ?? 0,
      part: int.tryParse(partController.text) ?? 1,
    );

    // تحديث الكائن المحلي لعرضه في الصفحة التالية
    widget.degree.HomeworkDeg = double.parse(homeworkController.text);
    widget.degree.AnserDeg = double.parse(anserController.text);
    widget.degree.ExsamDeg = double.parse(exsamController.text);
    widget.degree.AttendDeg = double.parse(attendController.text);
    widget.degree.endPart = double.parse(finalController.text);
    widget.degree.part = int.parse(partController.text);
    widget.degree.total = total;

    if (isSucss) {
      _showSnackBar('تم تعديل الدرجات بنجاح ✅', Colors.green);

      // العودة لصفحة العرض مع تحديث البيانات
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pushNamed(context, 'show_dgree_mngr', arguments: widget.degree);
      await SyncService.syncDegreesSafe();
    }else{
      _showSnackBar('حدث خطأ أثناء التعديل', Colors.red);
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
