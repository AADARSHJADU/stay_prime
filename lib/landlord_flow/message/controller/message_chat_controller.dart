import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MessageChatItem {
  MessageChatItem({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timeLabel,
    required this.showAvatar,
  });

  final String id;
  final String text;
  final bool isMe;
  final String timeLabel;
  final bool showAvatar;
}

/// Chat controller for Message tab only (separate from inquiry [ChatController]).
class MessageChatController extends GetxController {
  late final String peerName;
  late final String propertyTitle;
  late final bool isOnline;

  final messageController = TextEditingController();
  final scrollController = ScrollController();

  final RxList<MessageChatItem> messages = <MessageChatItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      peerName = (args['name'] as String?)?.trim().isNotEmpty == true
          ? args['name'] as String
          : 'Tim David';
      propertyTitle = (args['propertyTitle'] as String?) ?? '';
      isOnline = args['isOnline'] as bool? ?? true;
    } else {
      peerName = 'Tim David';
      propertyTitle = '2 BHK Apartment in San Francisco';
      isOnline = true;
    }
    _seedMessages();
  }

  void _seedMessages() {
    messages.assignAll([
      MessageChatItem(
        id: '1',
        text: 'Hi, I am interested in this property. Is it still available?',
        isMe: false,
        timeLabel: '10:30 AM',
        showAvatar: true,
      ),
      MessageChatItem(
        id: '2',
        text: 'Hi Tim, yes it is still available. would you like to schedule a visit?',
        isMe: true,
        timeLabel: '10:30 AM',
        showAvatar: false,
      ),
    ]);
  }

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    messages.add(
      MessageChatItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isMe: true,
        timeLabel: _formatTime(DateTime.now()),
        showAvatar: false,
      ),
    );
    messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void onAttach() {
    Get.snackbar('Attachment', 'Pick file — wire picker here', snackPosition: SnackPosition.BOTTOM);
  }

  void onCall() {
    Get.snackbar('Call', 'Start voice call', snackPosition: SnackPosition.BOTTOM);
  }

  void onVideo() {
    Get.snackbar('Video', 'Start video call', snackPosition: SnackPosition.BOTTOM);
  }

  void onMore() {
    Get.snackbar('More', 'Menu — add actions here', snackPosition: SnackPosition.BOTTOM);
  }

  String _formatTime(DateTime t) {
    var h = t.hour;
    final am = h >= 12 ? 'PM' : 'AM';
    if (h == 0) {
      h = 12;
    } else if (h > 12) {
      h -= 12;
    }
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m $am';
  }

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
