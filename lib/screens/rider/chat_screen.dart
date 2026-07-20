import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    // Pass passenger/driver name dynamically via Arguments or default fallback
    final String chatUserName =
        Get.arguments is String && (Get.arguments as String).isNotEmpty
            ? Get.arguments as String
            : 'Ride Support';

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: Responsive.w(16),
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child:
                  const Icon(Icons.person, size: 18, color: AppColors.primary),
            ),
            SizedBox(width: Responsive.w(10)),
            Text(chatUserName,
                style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: Responsive.sp(16),
                    fontWeight: FontWeight.w600)),
          ],
        ),
        // Phone Call action button completely removed as requested
        actions: const [],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty
                  ? Center(
                      child: Text('Start chatting about your ride...',
                          style: TextStyle(
                              color: AppColors.textGrey,
                              fontSize: Responsive.sp(13))),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(Responsive.pagePadding),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isMe = msg['isMe'] ?? true;
                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin:
                                EdgeInsets.symmetric(vertical: Responsive.h(4)),
                            padding: EdgeInsets.all(Responsive.w(12)),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? AppColors.primary
                                  : AppColors.scaffoldGrey,
                              borderRadius:
                                  BorderRadius.circular(Responsive.w(12)),
                            ),
                            child: Text(
                              msg['text'] ?? '',
                              style: TextStyle(
                                color: isMe ? Colors.white : AppColors.textDark,
                                fontSize: Responsive.sp(14),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            // Message Input Field
            Container(
              padding: EdgeInsets.all(Responsive.w(12)),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: Responsive.sp(14)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Responsive.w(24)),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: AppColors.scaffoldGrey,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(16),
                          vertical: Responsive.h(10),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: Responsive.w(8)),
                  IconButton(
                    icon: const Icon(Icons.send, color: AppColors.primary),
                    onPressed: () {
                      if (_messageController.text.trim().isNotEmpty) {
                        setState(() {
                          _messages.add({
                            'text': _messageController.text.trim(),
                            'isMe': true,
                          });
                          _messageController.clear();
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
