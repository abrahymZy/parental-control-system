import 'package:flutter/material.dart';
import 'school_model.dart';

class SchoolDisplayPage extends StatefulWidget {
  final bool isAdminMode;

  const SchoolDisplayPage({super.key, required this.isAdminMode});

  @override
  State<SchoolDisplayPage> createState() => _SchoolDisplayPageState();
}

class _SchoolDisplayPageState extends State<SchoolDisplayPage> {
  String schoolName = "";
  String schoolAddress = "";
  String schoolPhone = "";
  String schoolPrincipal = "";

  // وضع الإدارة (مخفي عن الزوار العاديين)
  bool isAdminMode = false;
  int countStudent = 0;
  int countTeachers = 0;
  int countClasses = 0;

  @override
  void initState() {
    super.initState();
    loadData();
    isAdminMode = widget.isAdminMode;
  }

  Future<void> loadData() async {
    final school = await School.getSchool();
    if (school != null) {
      countStudent = await School.countStudent();
      countTeachers = await School.countTeachers();
      countClasses = await School.countClasses();
      setState(() {
        schoolName = school.name;
        schoolAddress = school.address;
        schoolPhone = school.phone;
        schoolPrincipal = school.principal;
      });
    }
  }

  Future<void> updateSingleField() async {
    final updatedSchool = School(
      name: schoolName,
      address: schoolAddress,
      phone: schoolPhone,
      principal: schoolPrincipal,
    );
    await School.insertOrUpdateSchool(updatedSchool);
    loadData();
  }

  void _showEditDialog(
    String title,
    String currentValue,
    Function(String) onSave,
  ) {
    TextEditingController controller = TextEditingController(
      text: currentValue,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.edit_note, color: Colors.indigo),
            const SizedBox(width: 10),
            Text("تحديث $title"),
          ],
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: "القيمة الجديدة",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text);
              updateSingleField();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("حفظ التغييرات"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            // const Icon(Icons.auto_awesome, color: Colors.indigo),
            const SizedBox(width: 10),
            Text(
              "البوابة الرسمية للمؤسسة",
              style: TextStyle(
                color: Colors.indigo[900],
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- Hero Section (الواجهة الترحيبية للجمهور) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo[900]!, Colors.indigo[700]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    schoolName.isEmpty ? "مدرستنا المتميزة" : schoolName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "نصنع المستقبل بإيمان راسخ وعلم نافع",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 20,
                      letterSpacing: 1.1,
                  
                    ),
                  ),
                ],
              ),
            ),

            // --- قسم الإحصائيات (لعرض قوة المدرسة للزوار) ---
            _buildPublicStats(),

            // --- قسم معلومات التواصل والبيانات (البيانات التي يمكن للمدير تعديلها) ---
            Container(
              // maxWidth: 1100,
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "عن المؤسسة",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isAdminMode
                        ? "💡 تنبيه: أنت الآن في وضع الإدارة. يمكنك الضغط مطولاً على أي بطاقة أدناه لتحديث بياناتها فوراً."
                        : "المعلومات الرسمية الموثقة للمدرسة وتفاصيل التواصل.",
                    style: TextStyle(
                      color: isAdminMode ? Colors.orange[800] : Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 40),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: MediaQuery.of(context).size.width > 900
                        ? 2
                        : 1,
                    childAspectRatio: 3.2,
                    crossAxisSpacing: 25,
                    mainAxisSpacing: 25,
                    children: [
                      _buildInfoCard(
                        "الاسم الرسمي",
                        schoolName,
                        Icons.account_balance,
                        () => _showEditDialog(
                          "الاسم",
                          schoolName,
                          (v) => schoolName = v,
                        ),
                      ),
                      _buildInfoCard(
                        "الموقع والعنوان",
                        schoolAddress,
                        Icons.place,
                        () => _showEditDialog(
                          "العنوان",
                          schoolAddress,
                          (v) => schoolAddress = v,
                        ),
                      ),
                      _buildInfoCard(
                        "هاتف التواصل",
                        schoolPhone,
                        Icons.phone_in_talk,
                        () => _showEditDialog(
                          "الهاتف",
                          schoolPhone,
                          (v) => schoolPhone = v,
                        ),
                      ),
                      _buildInfoCard(
                        "مدير المؤسسة",
                        schoolPrincipal,
                        Icons.person_pin,
                        () => _showEditDialog(
                          "المدير",
                          schoolPrincipal,
                          (v) => schoolPrincipal = v,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // --- Footer (تذييل الموقع) ---
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                "© ٢٠٢٤ مدرسة $schoolName - جميع الحقوق محفوظة",
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // إحصائيات عامة تجذب الزوار
  Widget _buildPublicStats() {
    return Transform.translate(
      offset: const Offset(0, -30),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            
            children: [
              _buildStatBox("أعوام الخبرة", "25+", Colors.amber),
              const SizedBox(width: 15),
              _buildStatBox("خريج متميز", "1000+", Colors.blueAccent),
              const SizedBox(width: 15),
              _buildStatBox("نسبة النجاح", "90٪", Colors.greenAccent),
          
                ],
              ),
              SizedBox(height: 20,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

              _buildStatBox(
                "عدد الطلاب",
                countStudent.toString(),
                Colors.green,
              ),
              const SizedBox(width: 15),
              _buildStatBox(
                "عدد المدرسين",
                countTeachers.toString(),
                Colors.lightBlueAccent,
              ),
              const SizedBox(width: 15),
              _buildStatBox("عدد الصفوف", countClasses.toString(), Colors.grey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    );
  }

  // بطاقة عرض البيانات
  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    VoidCallback onLongPress,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isAdminMode ? Colors.indigo.withOpacity(0.02) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAdminMode
              ? Colors.indigo.withOpacity(0.3)
              : Colors.grey[200]!,
          width: 1.5,
        ),
      ),
      child: InkWell(
        // لا يعمل النقر المطول إلا للمدير
        onLongPress: isAdminMode ? onLongPress : null,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.indigo),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value.isEmpty ? "سيتم التحديث قريباً" : value,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              // أيقونة تظهر فقط في وضع الإدارة
              if (isAdminMode)
                const Icon(Icons.edit_outlined, size: 20, color: Colors.amber),
            ],
          ),
        ),
      ),
    );
  }
}

// كلاس مساعد لتوسيط المحتوى (Extension)
extension WebLayout on Widget {
  Widget get centered => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1200),
      child: this,
    ),
  );
}
