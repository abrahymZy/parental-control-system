import '../service/sync_service.dart';
import '../Models/student.dart';
import '../Models/classe.dart';
import '../Models/attendance.dart';
import 'package:flutter/material.dart';

class PrecentStus2 extends StatefulWidget {
  const PrecentStus2({super.key});

  @override
  _PrecentStus2State createState() => _PrecentStus2State();
}

class _PrecentStus2State extends State<PrecentStus2> {
  int selectedOption = 1; 
  List<int> attendance = [];
  List<Classe> classes = [];
  List<Student> students = [];

  int selectedMonth = DateTime.now().month;

  final List<String> months = [
    "يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو",
    "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر",
  ];

  String get todayDate =>
      "${DateTime.now().year}/${DateTime.now().month}/${DateTime.now().day}";
  String get selectDate =>
      "${DateTime.now().year}/$selectedMonth/${DateTime.now().day}";

  void getData() async {
    classes = await Classe.getAllManagment();

    final result = await Attendance.getStudentsAttendanceStatus(
      selectDate,
      selectedOption,
    );

    students.clear();
    attendance.clear();

    for (var row in result) {
      students.add(
        Student(
          stuId: row['Stu_id'],
          stuName: row['Stu_name'],
          classId: selectedOption,
          image: row['Emage'],
          state: row['state'],
          phone: row['phone'],
          className: row['Class_name'],
        ),
      );

      attendance.add(row['isAttend'] ?? -1);
    }

    if (mounted) {
      setState(() {});
    }
  }

  void saveAttendance() async {
    if (!await SyncService.isConnected()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يوجد اتصال بالإنترنت. تم الحفظ محلياً.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
    try {
      await Attendance.saveAttendanceList(attendance, students, todayDate);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تم رصد الحضور بنجاح لليوم',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        getData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e'), backgroundColor: Colors.red),
        );
      }
    }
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
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text('تحضير الطلاب'),
        ),
        body: Column(
          children: [
            /// Filter Section
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<int>(
                          value: selectedOption,
                          decoration: const InputDecoration(
                            labelText: "الفصل الدراسي",
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: classes.map((name) => DropdownMenuItem(
                            value: name.classId,
                            child: Text("${name.className} ${name.groupName}"),
                          )).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedOption = value!;
                              getData(); 
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<int>(
                          value: selectedMonth,
                          decoration: const InputDecoration(
                            labelText: "الشهر",
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: List.generate(12, (index) => DropdownMenuItem(
                            value: index + 1,
                            child: Text(months[index]),
                          )),
                          onChanged: (value) {
                            setState(() {
                              selectedMonth = value!;
                            });
                            getData();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        "تاريخ التحضير: $todayDate",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /// Students List
            Expanded(
              child: students.isEmpty
                  ? const Center(child: Text("لا يوجد طلاب في هذا الفصل"))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: attendance[index] == -1 
                                ? Colors.grey.withOpacity(0.2) 
                                : (attendance[index] == 1 ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2)),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            title: Text(
                              students[index].stuName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Row(
                              children: [
                                _buildStatusRadio(index, 1, "حاضر", Colors.green),
                                const SizedBox(width: 16),
                                _buildStatusRadio(index, 0, "غائب", Colors.red),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.history_rounded, color: Colors.blueGrey),
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  'precent_stus_1',
                                  arguments: students[index].stuId,
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),

            /// Save Button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: saveAttendance,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: const Text(
                    "حفظ وتحميل بيانات الحضور",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRadio(int index, int value, String label, Color color) {
    bool isSelected = attendance[index] == value;
    return InkWell(
      onTap: () => setState(() => attendance[index] = value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isSelected ? color : Colors.grey, width: 2),
              color: isSelected ? color : Colors.transparent,
            ),
            child: isSelected 
              ? const Icon(Icons.check, size: 12, color: Colors.white) 
              : null,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? color : Colors.grey.shade700,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
