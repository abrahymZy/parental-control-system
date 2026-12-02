import 'package:http/http.dart' as http;

import '../service/sync_service.dart';
import '../service/dbhelber.dart';

class Message {
  int MsgId;
  String MsgText;
  String? fromUser;
  String? toUser;
  int msgType;
  String date;

  Message({
    required this.MsgId,
    required this.MsgText,
    required this.fromUser,
    required this.toUser,
    required this.msgType,
    required this.date,
  });

  factory Message.fromMap(map) {
    return Message(
      MsgId: map["Msg_id"],
      MsgText: map["Msg_text"] ?? "",
      fromUser: map["from_user"],
      toUser: map["to_user"],
      msgType: map["Msg_type"],
      date: map["date"],
    );
  }

  static Future<List<Message>> getAllMassage() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? messag = await Dbhelber.db?.query(
      "Message_table",
    );
    List<Message> message = [];

    for (var i = 0; i < messag!.length; i++) {
      message.add(Message.fromMap(messag[i]));
    }
    return message;
  }

  static Future<bool> insertForAllUser({required String msg}) async {
    String date = DateTime.now().toIso8601String();

    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("Message_table", {
      "Msg_text": msg,
      "Msg_type": 1,
      "date": date,
    });

    return await SyncService.postData('Messages/Add', {
      "Msg_text": msg,
      "msg_type": 1,
      "sent_date": date,
    });
  }

  static Future<bool> insertForClass({
    required String msg,
    required int classId,
  }) async {
    String date = DateTime.now().toIso8601String();

    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("Message_table", {
      "Msg_text": msg,
      "to_user": classId.toString(),
      "Msg_type": 2,
      "date": date,
    });

    return await SyncService.postData('Messages/Add', {
      "msg_text": msg,
      "to_user": classId,
      "msg_type": 2,
      "sent_date": date,
    });
  }

  static Future<bool> insertForStudent({
    required String msg,
    required int stuId,
  }) async {
    String date = DateTime.now().toIso8601String();

    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("Message_table", {
      "Msg_text": msg,
      "to_user": stuId.toString(),
      "Msg_type": 3,
      "date": date,
    });

    return await SyncService.postData('Messages/Add', {
      "msg_text": msg,
      "to_user": stuId,
      "msg_type": 3,
      "sent_date": date,
    });
  }

  // جلب الرسائل الخاصة بالطالب (عامة + خاصة بالصف + خاصة بالطالب)
  static Future<List<Message>> getMessagesForStudent(
    int stuId,
    int classId,
  ) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? messages = await Dbhelber.db?.rawQuery(
      '''
      SELECT * FROM Message_table 
      WHERE Msg_type = 1 
      OR (Msg_type = 2 AND to_user = ?) 
      OR (Msg_type = 3 AND to_user = ?)
      ORDER BY Msg_id DESC
    ''',
      [classId.toString(), stuId.toString()],
    );

    List<Message> messageList = [];
    if (messages != null) {
      for (var map in messages) {
        messageList.add(Message.fromMap(map));
      }
    }
    return messageList;
  }

  static Future<List<Message>> getMessagesForAll() async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? messages = await Dbhelber.db?.rawQuery('''
      SELECT * FROM Message_table 
      WHERE Msg_type = 1 
      ORDER BY Msg_id DESC
    ''');

    List<Message> messageList = [];
    if (messages != null) {
      for (var map in messages) {
        messageList.add(Message.fromMap(map));
      }
    }
    return messageList;
  }

  // إرسال رسالة دردشة عامة (يقبل مرسل ومستقبل ونوع)
  static Future<bool> sendChatMessage({
    required String fromId,
    required String toId,
    required String msg,
    required int type,
  }) async {
    String date = DateTime.now().toIso8601String();

    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.insert("Message_table", {
      "Msg_text": msg,
      "from_user": fromId,
      "to_user": toId,
      "Msg_type": type,
      "date": date,
    });

    return await SyncService.postData('Messages/Add', {
      "msg_text": msg,
      "from_user": (fromId),
      "to_user": toId,
      "msg_type": type,
      "sent_date": date,
    });
  }

  // جلب رسائل المحادثة بين شخصين
  static Future<List<Message>> getChatMessages(
    String user1,
    String user2,
  ) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();

    List<Map<String, Object?>>? messages = await Dbhelber.db?.rawQuery(
      '''
      SELECT * FROM Message_table 
      WHERE (from_user = ? AND to_user = ?) 
      OR (from_user = ? AND to_user = ?)
      ORDER BY Msg_id ASC
    ''',
      [user1, user2, user2, user1],
    );

    List<Message> messageList = [];
    if (messages != null) {
      for (var map in messages) {
        messageList.add(Message.fromMap(map));
      }
    }
    return messageList;
  }

  // تحديث حالة الرسائل لتكون مقروءة (النوع 5)
  static Future<void> markAsRead(String fromContact, String toMe) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    await Dbhelber.db?.update(
      "Message_table",
      {"Msg_type": 5},
      where: "from_user = ? AND to_user = ? AND Msg_type = 4",
      whereArgs: [fromContact, toMe],
    );

    List<Map<String, dynamic>> unreadedMsgMap = await Dbhelber.db!.query(
      "Message_table",
      where: "from_user = ? AND to_user = ? AND Msg_type = 4",
      whereArgs: [fromContact, toMe],
    );

    for (var i = 0; i < unreadedMsgMap.length; i++) {
      Message unreadedMsg = Message.fromMap(unreadedMsgMap[i]);

      final response = await http
          .delete(
            Uri.parse('${SyncService.baseUrl}/Messages/${unreadedMsg.MsgId}'),
          )
          .timeout(Duration(seconds: 20));

      if (response.statusCode == 200) {
        await SyncService.postData('Messages/Add', {
          "msg_text": unreadedMsg.MsgText,
          "sender_id": fromContact,
          "receiver_id": toMe,
          "msg_type": 5,
          "sent_date": unreadedMsg.date,
        });
      }
    }
  }

  // جلب عدد الرسائل غير المقروءة
  static Future<int> getUnreadCount(String fromContact, String toMe) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    var result = await Dbhelber.db?.rawQuery(
      "SELECT COUNT(*) as count FROM Message_table WHERE from_user = ? AND to_user = ? AND Msg_type = 4",
      [fromContact, toMe],
    );
    return (result?.first["count"] as int?) ?? 0;
  }

  // جلب آخر رسالة بين مستخدمين
  static Future<Message?> getLastMessage(String user1, String user2) async {
    Dbhelber.db ??= await Dbhelber.createDataBaase();
    var result = await Dbhelber.db?.rawQuery(
      '''
      SELECT * FROM Message_table 
      WHERE (from_user = ? AND to_user = ?) 
      OR (from_user = ? AND to_user = ?)
      ORDER BY Msg_id DESC LIMIT 1
      ''',
      [user1, user2, user2, user1],
    );
    if (result != null && result.isNotEmpty) {
      return Message.fromMap(result.first);
    }
    return null;
  }
}
