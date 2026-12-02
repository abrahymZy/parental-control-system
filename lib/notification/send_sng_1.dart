import '../service/sync_service.dart';
import 'package:final_project/Models/Message.dart';
import 'package:final_project/Models/classe.dart';
import 'package:final_project/Models/student.dart';
import 'package:flutter/material.dart';

class SendSng1 extends StatefulWidget {
  @override
  SendSng1State createState() => SendSng1State();
}

class SendSng1State extends State<SendSng1> {
  String selectedOption = 'لكل الطلاب';
  int? selectedThing; // جعلته قابلاً للإلغاء لتجنب الأخطاء
  List<dynamic> data = [];
  final TextEditingController messageController = TextEditingController();

  // ألوان التطبيق
  final Color primaryColor = const Color(0xFF6366F1); // Indigo حديث
  final Color backgroundColor = const Color(0xFFF8FAFC);

  void getData() async {
    data = []; // تفريغ البيانات القديمة أثناء التحميل
    if (selectedOption == 'حسب الصف') {
      data = await Classe.getAllManagment();
    } else if (selectedOption == 'حسب الطالب') {
      data = await Student.getAllStudent();
    }

    setState(() {
      // تعيين أول قيمة تلقائياً إذا كانت القائمة غير فارغة
      if (data.isNotEmpty) {
        selectedThing = (selectedOption == 'حسب الصف')
            ? data[0].classId
            : data[0].stuId;
      } else {
        selectedThing = null;
      }
    });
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
            'إرسال الإشعارات',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: primaryColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "تحديد المستلمين",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 15),

              // أزرار اختيار نوع الإرسال
              Row(
                children: [
                  _buildModernOption('لكل الطلاب', Icons.groups_rounded),
                  const SizedBox(width: 10),
                  _buildModernOption('حسب الصف', Icons.class_rounded),
                  const SizedBox(width: 10),
                  _buildModernOption('حسب الطالب', Icons.person_rounded),
                ],
              ),

              const SizedBox(height: 30),

              // قائمة الاختيار المنسدلة (تظهر فقط عند الحاجة)
              if (selectedOption != 'لكل الطلاب') ...[
                const Text(
                  "اختيار الوجهة",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: DropdownButtonFormField<int>(
                    value: selectedThing,
                    decoration: const InputDecoration(border: InputBorder.none),
                    items: data.map<DropdownMenuItem<int>>((item) {
                      bool isClass = item is Classe;
                      return DropdownMenuItem(
                        value: isClass ? item.classId : item.stuId,
                        child: Text(isClass ? item.className : item.stuName),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedThing = value),
                  ),
                ),
              ],

              const SizedBox(height: 30),

              // منطقة كتابة الرسالة
              const Text(
                "نص الإشعار",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    TextField(
                      controller: messageController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'اكتب تفاصيل الإشعار هنا...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _sendMessage,
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "إرسال الآن",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ودجت مخصصة لخيارات الفلترة
  Widget _buildModernOption(String title, IconData icon) {
    bool isSelected = selectedOption == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedOption = title;
            getData();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 5,
                    ),
                  ],
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey[600],
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة الإرسال مع تحسين تجربة المستخدم
  void _sendMessage() async {
    if (!await SyncService.isConnected()) {
      _showSnackBar(
        'لا يوجد اتصال بالإنترنت. يرجى المحاولة بعد الإتصال بالإنترنت.',
        Colors.redAccent,
      );
      return;
    }

    if (messageController.text.isEmpty) {
      _showSnackBar("يرجى كتابة نص الرسالة", Colors.orange);
      return;
    }

    if (selectedOption != "لكل الطلاب" && selectedThing == null) {
      _showSnackBar("يرجى اختيار الوجهة", Colors.orange);
      return;
    }

    bool result = false;
    try {
      if (selectedOption == "لكل الطلاب") {
        result = await Message.insertForAllUser(msg: messageController.text);
      } else if (selectedOption == "حسب الصف") {
        result = await Message.insertForClass(
          msg: messageController.text,
          classId: selectedThing!,
        );
      } else if (selectedOption == "حسب الطالب") {
        result = await Message.insertForStudent(
          msg: messageController.text,
          stuId: selectedThing!,
        );
      }

      if (result) {
        _showSnackBar("تم إرسال الإشعار بنجاح", Colors.green);
        messageController.clear();
      }
    } catch (e) {
      _showSnackBar("حدث خطأ أثناء الإرسال", Colors.red);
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
