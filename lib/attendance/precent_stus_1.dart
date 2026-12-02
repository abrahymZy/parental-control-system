import 'package:flutter/material.dart';

import '../Models/attendance.dart';

class precent_stus_1 extends StatefulWidget {
  final int? studentId;
  const precent_stus_1({super.key, this.studentId});

  @override
  _precent_stus_1State createState() => _precent_stus_1State();
}

class _precent_stus_1State extends State<precent_stus_1> {
  String selectedReport = "يناير";

  List<Attendance> attendance = [];

  List<Attendance> filterattendance = [];

  void getData() async {
    attendance = await Attendance.getAllAttendance();
    filterattendance = attendance;

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getData();
    print(attendance);
  }

  
  @override
  Widget build(BuildContext context) {
    // int indexWeek = 0;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueAccent,
          elevation: 2,
          title: Text(
            " عرض كشف الطالب",
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),

        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              const Text(
                "خالد محمد علي",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              // Dropdown
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton(
                  isExpanded: true,
                  underline: SizedBox(),
                  value: selectedReport,
                  items:
                      [
                            "يناير",
                            "فبراير",
                            "مارس",
                            "إبريل",
                            "مايو",
                            "يونيو",
                            "يوليو",
                            "أغسطس",
                            "سبتمبر",
                            "أكتوبر",
                            "نوفمبر",
                            "ديسمبر",
                          ]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (val) {
                    setState(() => selectedReport = val!);
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Label row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (int i = 1; i <= 5; i++)
                    Text(
                      "اليوم $i",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 5),

             Expanded(
  child: ListView.builder(
    itemCount: (attendance.length / 5).ceil(),
    itemBuilder: (context, weekIndex) {
      return Container(
        margin: EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "الأسبوع ${weekIndex + 1}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (dayIndex) {
                int realIndex = weekIndex * 5 + dayIndex;


                if (realIndex >= attendance.length) {
                  return SizedBox();
                }

                bool present =
                    attendance[realIndex].isAttend == 1;

                return Icon(
                  present ? Icons.check_box : Icons.close,
                  color: present ? Colors.green : Colors.red,
                );
              }),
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
      ),
    );
  }
}
