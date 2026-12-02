import 'package:final_project/Models/current_user.dart';
import 'package:final_project/Models/degrees.dart';
import 'package:flutter/material.dart';

class ShowDgreeMngr extends StatelessWidget {
  const ShowDgreeMngr({super.key, required this.degreesData});

  final Degrees degreesData;

  // ألوان الثيم الموحد
  final Color primaryColor = const Color(0xFF6366F1);
  final Color accentColor = const Color(0xFF8B5CF6);
  final Color backgroundColor = const Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text(
            'كشف الدرجات التفصيلي',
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
              // بطاقة المادة والنتيجة الكلية
              _buildHeaderScore(),
              const SizedBox(height: 25),

              // بطاقة تفاصيل الدرجات
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      _buildGradeRow(
                        'الامتحان النهائي',
                        degreesData.endPart,
                        Icons.star_rounded,
                        isGold: true,
                      ),
                      const Divider(height: 30),
                      _buildGradeRow(
                        'الواجبات المنزلية',
                        degreesData.HomeworkDeg,
                        Icons.home_work_rounded,
                      ),
                      _buildGradeRow(
                        'الاختبار الشفوي',
                        degreesData.AnserDeg,
                        Icons.record_voice_over_rounded,
                      ),
                      _buildGradeRow(
                        'الاختبار التحريري',
                        degreesData.ExsamDeg,
                        Icons.description_rounded,
                      ),
                      _buildGradeRow(
                        'الحضور والمواظبة',
                        degreesData.AttendDeg,
                        Icons.event_available_rounded,
                      ),
                      const Divider(height: 30),
                      _buildGradeRow(
                        "الفصل الدراسي (الترم)",
                        degreesData.part,
                        Icons.numbers_outlined,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // زر التعديل (يظهر فقط لغير الطلاب)
              if (LoggedUser.userType != 'student' &&
                  LoggedUser.userType != "teacher")
                _buildEditButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderScore() {
    if (degreesData.total == -1.0 && degreesData.AnserDeg != -1.0) {
      degreesData.total =
          degreesData.AnserDeg +
          degreesData.ExsamDeg +
          degreesData.AttendDeg +
          degreesData.HomeworkDeg;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primaryColor, accentColor]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            degreesData.subName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            "المجموع الكلي",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Text(
            degreesData.total != -1.0 ? degreesData.total.toString() : "—",
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeRow(
    String title,
    var value,
    IconData icon, {
    bool isGold = false,
  }) {
    String displayValue = (value == -1.0) ? "لم ترصد" : value.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isGold ? Colors.amber.withOpacity(0.1) : backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isGold ? Colors.amber[800] : primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const Spacer(),
          Text(
            displayValue,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isGold ? Colors.amber[900] : const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushNamed(context, 'edit_dgree', arguments: degreesData);
        },
        icon: const Icon(Icons.edit_rounded, color: Colors.white),
        label: const Text(
          'تعديل هذه البيانات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 5,
          shadowColor: primaryColor.withOpacity(0.4),
        ),
      ),
    );
  }
}
