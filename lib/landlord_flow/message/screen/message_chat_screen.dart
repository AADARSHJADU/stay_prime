import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/message/controller/message_chat_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

/// Chat screen opened from Message tab (not inquiry chat).
class MessageChatScreen extends StatefulWidget {
  const MessageChatScreen({super.key});

  @override
  State<MessageChatScreen> createState() => _MessageChatScreenState();
}

class _MessageChatScreenState extends State<MessageChatScreen> {
  late final MessageChatController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(MessageChatController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.scrollController.hasClients) {
        controller.scrollController.jumpTo(
          controller.scrollController.position.maxScrollExtent,
        );
      }
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<MessageChatController>()) {
      Get.delete<MessageChatController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: InkWell(
          onTap: Get.back,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: SvgPicture.asset(ProjectImages.arrowBack, width: 15, height: 15),
          ),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColor.primaryColor.withOpacity(0.12),
              backgroundImage: AssetImage(ProjectImages.chatPerson),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.peerName,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: controller.isOnline ? const Color(0xff22BB63) : AppColor.greyColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        controller.isOnline ? 'Online' : 'Offline',
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 15),
        //     child: Row(
        //       children: [
        //         InkWell(
        //           // onTap: controller.onCall,
        //           child: SvgPicture.asset(ProjectImages.call, color: AppColor.blackColor, width: 15, height: 15),
        //         ),
        //         const SizedBox(width: 15),
        //         GestureDetector(
        //           // onTap: controller.onVideo,
        //           child: SvgPicture.asset(ProjectImages.videoCall, width: 19, height: 15),
        //         ),
        //         const SizedBox(width: 15),
        //         GestureDetector(
        //           // onTap: controller.onMore,
        //           child: SvgPicture.asset(ProjectImages.more, width: 13, height: 5),
        //         ),
        //       ],
        //     ),
        //   ),
        // ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView(
                controller: controller.scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: const Color(0xffe5e5e5)),
                      ),
                      child: Text(
                        'Today',
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...controller.messages.map((m) => _MessageChatBubble(message: m)),
                ],
              ),
            ),
          ),
          _buildInputBar(controller),
        ],
      ),
    );
  }

  Widget _buildInputBar(MessageChatController c) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: c.onAttach,
              child: SvgPicture.asset(ProjectImages.uploadDocument, width: 20, height: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColor.whiteColor,
                    borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54.withOpacity(0.2),
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                // elevation: 2,
                // color: AppColor.whiteColor,
                // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                child: TextField(
                  controller: c.messageController,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.done,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500,fontSize: 12, color: Color(0xff696D8B)),
                  decoration: InputDecoration(
                    hintText: 'Type a message.....',
                    hintStyle: GoogleFonts.poppins(
                      color: Color(0xff696D8B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    filled: true,
                    fillColor: AppColor.whiteColor,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => c.sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: c.sendMessage,
              child: SvgPicture.asset(ProjectImages.sendMsg, height: 40, width: 40),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageChatBubble extends StatelessWidget {
  const _MessageChatBubble({required this.message});

  final MessageChatItem message;

  @override
  Widget build(BuildContext context) {
    if (message.isMe) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                decoration: BoxDecoration(
                  color: const Color(0xffE9F2FF),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      message.text,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message.timeLabel,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.showAvatar)
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColor.primaryColor.withOpacity(0.12),
              backgroundImage: AssetImage(ProjectImages.chatPerson),
            )
          else
            const SizedBox(width: 32),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xffF5F5F7),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    message.timeLabel,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
