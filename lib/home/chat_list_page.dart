import 'package:flutter/material.dart';
import '../Models/current_user.dart';
import '../Models/user.dart';

import '../Models/Message.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class ContactWithMeta {
  final User user;
  final Message? lastMessage;
  final int unreadCount;

  ContactWithMeta({
    required this.user,
    this.lastMessage,
    this.unreadCount = 0,
  });
}

class _ChatListPageState extends State<ChatListPage> {
  List<ContactWithMeta> contacts = [];
  List<ContactWithMeta> filteredContacts = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => isLoading = true);
    
    List<User> rawUsers;
    if (LoggedUser.userType == 'admin') {
      rawUsers = await User.getStudents();
    } else {
      rawUsers = await User.getAdmins();
    }

    List<ContactWithMeta> metaList = [];
    String myId = LoggedUser.user!.userId;

    for (var u in rawUsers) {
      final lastMsg = await Message.getLastMessage(myId, u.userId.replaceFirst("s_", '-'));
      final unread = await Message.getUnreadCount(u.userId.replaceFirst("s_", '-'), myId);
      metaList.add(ContactWithMeta(
        user: u,
        lastMessage: lastMsg,
        unreadCount: unread,
      ));
    }

    // ترتيب المراسلات حسب تاريخ آخر رسالة (الأحدث أولاً)
    metaList.sort((a, b) {
      if (a.lastMessage == null && b.lastMessage == null) return 0;
      if (a.lastMessage == null) return 1;
      if (b.lastMessage == null) return -1;
      return b.lastMessage!.date.compareTo(a.lastMessage!.date);
    });

    contacts = metaList;
    filteredContacts = contacts;
    setState(() => isLoading = false);
  }

  void _filterContacts(String query) {
    setState(() {
      filteredContacts = contacts
          .where((c) => c.user.userName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(LoggedUser.userType == 'admin' ? 'محادثات الطلاب' : 'محادثات الإدارة'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _loadContacts,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: searchController,
                onChanged: _filterContacts,
                decoration: InputDecoration(
                  hintText: 'ابحث عن اسم...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredContacts.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredContacts.length,
                          itemBuilder: (context, index) {
                            final contactMeta = filteredContacts[index];
                            return _buildContactTile(contactMeta);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'لا يوجد محادثات حالياً',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(ContactWithMeta meta) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: Text(
                meta.user.userName[0].toUpperCase(),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            if (meta.unreadCount > 0)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${meta.unreadCount}',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              meta.user.userName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (meta.lastMessage != null)
              Text(
                _formatTime(meta.lastMessage!.date),
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            meta.lastMessage?.MsgText ?? (meta.user.userId.startsWith('s_') ? 'طالب' : 'إدارة'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: meta.unreadCount > 0 ? Colors.black87 : Colors.grey.shade600,
              fontSize: 13,
              fontWeight: meta.unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        onTap: () async {
          await Navigator.pushNamed(
            context,
            'ChatPage',
            arguments: meta.user,
          );
          _loadContacts(); // تحديث القائمة بعد العودة من المحادثة
        },
      ),
    );
  }

  String _formatTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      if (date.year == now.year && date.month == now.month && date.day == now.day) {
        return "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
      }
      return "${date.day}/${date.month}";
    } catch (e) {
      return "";
    }
  }
}
