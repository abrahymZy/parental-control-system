import '../Models/current_user.dart';
import '../Models/student.dart';
import '../Models/Message.dart';
import 'package:flutter/material.dart';

class ShowSng extends StatefulWidget {
  const ShowSng({super.key});

  @override
  State<ShowSng> createState() => _ShowSngState();
}

class _ShowSngState extends State<ShowSng> {
  List<Message> notification = [];
  List<Message> filtrNotification = [];

  // ألوان الثيم الموحد
  final Color primaryColor = const Color(0xFF6366F1);
  final Color accentColor = const Color(0xFF8B5CF6);
  final Color backgroundColor = const Color(0xFFF8FAFC);

  void getData() async {
    if (LoggedUser.userType == "student" && LoggedUser.user != null) {
      int id = int.parse(LoggedUser.user!.userId.substring(2));
      var stu = await Student.getStudentById(id);
      if (stu != null) {
        notification = await Message.getMessagesForStudent(id, stu.classId);
      }
    } else if (LoggedUser.user != null && LoggedUser.userType != "teacher") {
      notification = await Message.getMessagesForAll();
    } else {
      notification = await Message.getMessagesForAll();
    }
    filtrNotification = notification;
    if (mounted) setState(() {});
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
            'مركز الإشعارات',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: getData,
            ),
          ],
        ),
        body: filtrNotification.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: filtrNotification.length,
                itemBuilder: (context, index) {
                  final item = filtrNotification[index];
                  return _buildNotificationCard(item);
                },
              ),
      ),
    );
  }

  Widget _buildNotificationCard(Message item) {
    Color typeColor = _getTypeColor(item.msgType);
    item.date = item.date.replaceAll('T', ' ').replaceAll('Z', '');
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // شريط جانبي ملون حسب نوع الإشعار
              Container(width: 6, color: typeColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // تصنيف الإشعار كـ Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: typeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getIconData(item.msgType),
                                  size: 14,
                                  color: typeColor,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  _typeNotification(item.msgType),
                                  style: TextStyle(
                                    color: typeColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // الوقت
                          Text(
                            item.date
                                .split(" ")[1]
                                .split(".")[0]
                                .substring(0, 5),
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.MsgText,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 14,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.date.split(" ")[0],
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 15),
          Text(
            "لا توجد إشعارات حالياً",
            style: TextStyle(color: Colors.grey[500], fontSize: 18),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(int type) {
    switch (type) {
      case 1:
        return Colors.orange; // إعلان عام
      case 2:
        return Colors.blue; // إعلان صف
      case 3:
        return Colors.redAccent; // إعلان طالب
      default:
        return primaryColor;
    }
  }

  IconData _getIconData(int type) {
    switch (type) {
      case 1:
        return Icons.campaign_rounded;
      case 2:
        return Icons.groups_rounded;
      case 3:
        return Icons.person_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  String _typeNotification(int type) {
    switch (type) {
      case 1:
        return "إعلان عام";
      case 2:
        return "إعلان الصف";
      case 3:
        return "تنبيه خاص";
      default:
        return "إشعار";
    }
  }
}
