import 'package:final_project/Models/degrees.dart';
import 'package:flutter/material.dart';

class ShowDgree extends StatefulWidget {
  final int? studentId;
  const ShowDgree({super.key, this.studentId});

  @override
  State<ShowDgree> createState() => ShowDgreeState();
}

class ShowDgreeState extends State<ShowDgree> {
  List<Degrees> degrees = [];
  List<Degrees> filtterDegrees = [];

  // ألوان الثيم الموحد
  final Color primaryColor = const Color(0xFF6366F1);
  final Color accentColor = const Color(0xFF8B5CF6);
  final Color backgroundColor = const Color(0xFFF8FAFC);

  void getData() async {
    if (widget.studentId != null) {
      degrees = await Degrees.getAllDegreesByStudent(widget.studentId!);
    } else {
      degrees = await Degrees.getAllDegrees();
    }
    filtterDegrees = degrees;
    setState(() {});
  }

  // دالة لتحديد لون التقدير
  Color getStatusColor(String state) {
    switch (state) {
      case "ممتاز":
        return Colors.green;
      case "جيد جداً":
        return Colors.blue;
      case "جيد":
        return Colors.orange;
      case "مقبول":
        return Colors.blueGrey;
      default:
        return Colors.red;
    }
  }

  String stateDegree(double deg) {
    if (deg >= 90) return "ممتاز";
    if (deg >= 80) return "جيد جداً";
    if (deg >= 65) return "جيد";
    if (deg >= 50) return "مقبول";
    return "راسب";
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
            'سجل الدرجات',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        body: degrees.isEmpty
            ? Center(
                child: Text(
                  "لا توجد درجات مسجلة حالياً",
                  style: TextStyle(color: Colors.grey[600]),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 20,
                ),
                itemCount: degrees.length,
                itemBuilder: (context, index) {
                  final item = degrees[index];
                  final double currentDeg = (item.total != -1.0)
                      ? item.total
                      : (item.ExsamDeg != -1.0)
                      ? (item.AnserDeg +
                            item.AttendDeg +
                            item.ExsamDeg +
                            item.HomeworkDeg)
                      : item.endPart;
                  final String status = stateDegree(currentDeg);
                  final Color statusColor = getStatusColor(status);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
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
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryColor.withOpacity(0.1),
                              accentColor.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Text(
                            item.subName.substring(0, 1), // أول حرف من المادة
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        item.subName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 14,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "الترم: ${item.part == 1 ? "الأول" : "الثاني"}",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              // مربع التقدير (Badge)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "الدرجة: $currentDeg",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Container(
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: primaryColor,
                          ),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              'show_dgree_mngr',
                              arguments: item,
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
