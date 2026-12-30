import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/common/widgets/secure_chat_attachment.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';
import '../../../tenant_flow/inquiry_chat/model/get_all_message_chat_model.dart';
import '../controller/chat_controller.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ChatController());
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
    if (Get.isRegistered<ChatController>()) {
      Get.delete<ChatController>();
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
        leading:InkWell(
            onTap:Get.back,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: SvgPicture.asset(ProjectImages.arrowBack,width: 15,height: 15,),
            )),
        titleSpacing: 0,
        title: Row(
          children: [
            /*CircleAvatar(
              radius: 24,
              backgroundColor: AppColor.primaryColor.withOpacity(0.1),
              backgroundImage: controller.image.isNotEmpty
                  ? NetworkImage(controller.image.toString())
                  : AssetImage(ProjectImages.chatPerson),
            ),*/
            ClipOval(
              child: controller.image != null &&
                  controller.image.isNotEmpty
                  ? Image.network(
                controller.image,
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    ProjectImages.personImg,
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                  );
                },
              )
                  : Image.asset(
                ProjectImages.personImg,
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            // CircleAvatar(
            //   radius: 20,
            //   backgroundColor: AppColor.primaryColor.withOpacity(0.12),
            //   backgroundImage: AssetImage(ProjectImages.chatPerson),
            // ),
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
                  Obx((){
                    return Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: controller.isOnline.value ? const Color(0xff22BB63) : AppColor.greyColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          controller.isOnline.value ? 'Online' : 'Offline',
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
        actions: [
           InkWell(
             onTap: (){
               showUpdateStatusDialog(
                 context,
                 int.parse(controller.enquiryId.toString()),
               );
             },
             child: Padding(
               padding: const EdgeInsets.only(right: 25),
               child: SvgPicture.asset(ProjectImages.more,width: 8,height: 6,),
             ),
           )
          // IconButton(
          //   icon: Icon(Icons.phone_outlined, color: AppColor.primaryColor, size: 22),
          //   onPressed: controller.onCall,
          // ),
          // IconButton(
          //   icon: Icon(Icons.videocam_outlined, color: AppColor.primaryColor, size: 24),
          //   onPressed: controller.onVideo,
          // ),
          // IconButton(
          //   icon: Icon(Icons.more_vert, color: AppColor.textColor, size: 22),
          //   onPressed: controller.onMore,
          // ),
        ],
      ),
      body: Column(
        children: [
          if (controller.purpose == 'sale') _salePropertyBanner(controller),
          // Expanded(
          //   child: Obx(
          //     () => ListView(
          //       controller: controller.scrollController,
          //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          //       children: [
          //         Center(
          //           child: Container(
          //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          //             decoration: BoxDecoration(
          //               // color: AppColor.greyColor,
          //               borderRadius: BorderRadius.circular(30),
          //               border: Border.all(
          //                 color: Color(0xffe5e5e5),width: 1
          //               )
          //             ),
          //             child: Text(
          //               'Today',
          //               style: GoogleFonts.poppins(
          //                 color: AppColor.textColor,
          //                 fontSize: 11,
          //                 fontWeight: FontWeight.w500,
          //               ),
          //             ),
          //           ),
          //         ),
          //         const SizedBox(height: 16),
          //         ...controller.messages.map((m) => _MessageBubble(message: m)),
          //       ],
          //     ),
          //   ),
          // ),
          // ListView mein — controller.messages ab Items list hai
          Expanded(
            child: Obx(
                  () {
                if (controller.isLoading.value && controller.messages.isEmpty) {
                  return  Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,));
                }
                return ListView(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: const Color(0xffe5e5e5), width: 1),
                        ),
                        child: Text('Today',
                            style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w500)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Items directly pass ho raha hai
                    ...controller.getAllMessages.map(
                          (item) => _MessageBubble(
                            receiverImg: controller.image.toString(),
                        enquiryId: controller.enquiryId,
                        message: item,
                        isMe: item.senderId == controller.myUserId.value,
                            timeLabel: controller.formatTime(item.createdAt),
                        // timeLabel: controller.formatTime('03:22 PM'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          _buildInputBar(controller),
        ],
      ),
    );
  }

  Widget _salePropertyBanner(ChatController c) {
    final locParts = [c.city, c.state, c.country]
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final location = c.address.isNotEmpty ? c.address : locParts.join(', ');
    final priceText = c.salePrice != null && c.salePrice! > 0
        ? ListingUtils.formatPriceNumber(c.salePrice!, currency: c.currency)
        : '';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.primaryColor.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (c.imageAsset.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: c.imageAsset.startsWith('http')
                  ? Image.network(
                      c.imageAsset,
                      width: 68,
                      height: 54,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 68,
                        height: 54,
                        color: AppColor.greyColor,
                        child: Icon(Icons.home_work_outlined,
                            color: AppColor.whiteColor),
                      ),
                    )
                  : Container(
                      width: 68,
                      height: 54,
                      color: AppColor.primaryColor.withOpacity(0.1),
                      child: Icon(Icons.home_work_outlined,
                          color: AppColor.primaryColor),
                    ),
            ),
          if (c.imageAsset.isNotEmpty) const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'FOR SALE',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ),
                    if (priceText.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        priceText,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  c.propertyTitle.isNotEmpty
                      ? c.propertyTitle
                      : 'Property Enquiry',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
                if (location.isNotEmpty)
                  Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: const Color(0xff6B7280),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(ChatController c) {
    return Obx(() {
      if (c.isEnquiryClosed) {
        return SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xffF3F4F6),
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Text(
              'This enquiry has been marked as ${c.enquiryStatus.value}. Messaging is closed.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xff6B7280),
              ),
            ),
          ),
        );
      }
      return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 15),
        // decoration: BoxDecoration(
        //   color: AppColor.whiteColor,
        //   boxShadow: [
        //     BoxShadow(
        //       color: Colors.black.withOpacity(0.06),
        //       blurRadius: 10,
        //       offset: const Offset(0, -2),
        //     ),
        //   ],
        // ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // SvgPicture.asset(ProjectImages.uploadDocument,width: 20,height: 20,),
            InkWell(
              onTap: () => _showAttachmentSheet(context, c),   // 👈 NEW
              child: SvgPicture.asset(ProjectImages.uploadDocument, width: 25, height: 25),
            ),

            SizedBox(width: 10,),
            // IconButton(
            //   icon: Icon(Icons.attach_file, color: AppColor.textColor, size: 24),
            //   onPressed: c.onAttach,
            //   padding: EdgeInsets.zero,
            //   constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            // ),
            Expanded(
              child: Container(
                // elevation: 2,
                // color: AppColor.whiteColor,
                // shape: RoundedRectangleBorder(
                //   borderRadius: BorderRadius.circular(5)
                // ),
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
                child: TextField(
                  controller: c.messageController,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  style: GoogleFonts.poppins(
                    color: Color(0xff696D8B),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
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
              child:  SvgPicture.asset(ProjectImages.sendMsg,height: 40,width: 40,),
            ),
          ],
        ),
      ),
    );
    });
  }


  void _showAttachmentSheet(BuildContext context, ChatController c) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Camera'),
              onTap: () async {
                Navigator.pop(context);
                await c.pickFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () async {
                Navigator.pop(context);
                await c.pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: const Text('Document (PDF / DOC / Image)'),
              onTap: () async {
                Navigator.pop(context);
                await c.pickDocument();
              },
            ),
          ],
        ),
      ),
    );
  }
  Future<void> showUpdateStatusDialog(
      BuildContext context,
      int enquiryId,
      ) async {
    String selectedStatus = "resolved";

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7)
            ),
              title:  Text("Update Conversation Status"),
              content: DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration:  InputDecoration(
                  labelText: "Select Status",
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: BorderSide(
                      color: AppColor.primaryColor,width: 1
                    )
                  )
                ),
                items: const [
                  // DropdownMenuItem(
                  //   value: "open",
                  //   child: Text("Open"),
                  // ),
                  DropdownMenuItem(
                    value: "resolved",
                    child: Text("Resolved"),
                  ),
                  DropdownMenuItem(
                    value: "closed",
                    child: Text("Closed"),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => selectedStatus = value);
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    controller.updateEnquiryStatus(
                      enquiryId: enquiryId,
                      status: selectedStatus,
                    );
                  },
                  child: const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.timeLabel,
    required this.receiverImg,
    required this.enquiryId,
  });

  final Items message;   // ← Items model directly
  final bool isMe;
  final String timeLabel;
  final String receiverImg;
  final String enquiryId;

  // Widget _attachmentWidget() {
  //   final path = message.attachment ?? '';
  //   final attachment = message.attachment ?? '';
  //   print('path===$path');
  //   final isLocalFile = !attachment.startsWith('http');
  //   print('isLocalFile---$isLocalFile');
  //   return ClipRRect(
  //     borderRadius: BorderRadius.circular(8),
  //     child: isLocalFile
  //         ? Image.file(File(attachment), width: 180, height: 180, fit: BoxFit.cover)
  //         : Image.network(
  //        path,
  //       width: 180,
  //       height: 180,
  //       fit: BoxFit.cover,
  //       loadingBuilder: (ctx, child, progress) => progress == null
  //           ? child
  //           : const SizedBox(
  //         width: 180,
  //         height: 180,
  //         child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
  //       ),
  //     )
  //
  //   );
  // }
  //
  // Widget _attachmentWidgetGet() {
  //   final path = message.attachmentUrl ?? '';
  //   return ClipRRect(
  //     borderRadius: BorderRadius.circular(8),
  //     child: Image.network(
  //        AppConstant.baseUrl+ path,
  //       width: 180,
  //       height: 180,
  //       fit: BoxFit.cover,
  //       loadingBuilder: (ctx, child, progress) => progress == null
  //           ? child
  //           : const SizedBox(
  //         width: 180,
  //         height: 180,
  //         child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
  //       ),
  //     )
  //
  //   );
  // }
  // ─── Unified: local optimistic path YA server se aaya relative path — dono handle ───
  String? get _resolvedAttachmentPath {
    // Pehle local optimistic path check karo (jab abhi-abhi pick karke bheja ho)
    final local = message.attachment ?? '';
    if (local.isNotEmpty) return local;

    // Warna GET history se aaya server path
    final fromApi = message.attachmentUrl ?? '';
    if (fromApi.isNotEmpty) return fromApi;

    return null;
  }

  Widget _attachmentWidget() {
    final path = _resolvedAttachmentPath;
    if (path == null || path.isEmpty) return const SizedBox();

    return SecureChatAttachment(
      enquiryId: enquiryId,
      messageId: message.id?.toString() ?? '',
      attachmentUrl: message.attachmentUrl,
      attachmentType: message.attachmentType,
      localPath: message.attachment,
      isMe: isMe,
    );
  }
  @override
  Widget build(BuildContext context) {
    final hasAttachment = _resolvedAttachmentPath != null;
    if (isMe) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Container(
                constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.78),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                decoration: BoxDecoration(
                  color: const Color(0xffE9F2FF),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (hasAttachment) ...[
                      _attachmentWidget(),
                      const SizedBox(height: 6),
                    ],
                    if ((message.content ?? '').isNotEmpty)
                    Text(
                      message.content ?? '',
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeLabel,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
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

    // Receiver side (landlord)
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CircleAvatar(
          //   radius: 16,
          //   backgroundColor: AppColor.primaryColor.withOpacity(0.12),
          //   backgroundImage: AssetImage(ProjectImages.chatPerson),
          // ),
          ClipOval(
            child: receiverImg != null &&
                receiverImg.isNotEmpty
                ? Image.network(
              receiverImg,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  ProjectImages.personImg,
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                );
              },
            )
                : Image.asset(
              ProjectImages.personImg,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xffF5F5F7),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasAttachment) ...[
                    _attachmentWidget(),
                    const SizedBox(height: 6),
                  ],
                  if ((message.content ?? '').isNotEmpty)
                  Text(
                    message.content ?? '',
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    timeLabel,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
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
// class _MessageBubble extends StatelessWidget {
//   const _MessageBubble({required this.message});
//
//   final ChatMessage message;
//
//   @override
//   Widget build(BuildContext context) {
//     if (message.isMe) {
//       return Padding(
//         padding: const EdgeInsets.only(bottom: 12),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.end,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             Flexible(
//               child: Container(
//                 constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
//                 padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xffE9F2FF),
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(5),
//                     topRight: Radius.circular(5),
//                     bottomLeft: Radius.circular(5),
//                     bottomRight: Radius.circular(5),
//                   ),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       message.text,
//                       style: GoogleFonts.poppins(
//                         color: AppColor.textColor,
//                         fontSize: 13,
//                         fontWeight: FontWeight.w500,
//                         height: 1.35,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       message.timeLabel,
//                       style: GoogleFonts.poppins(
//                         color: AppColor.textColor,
//                         fontSize: 10,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (message.showAvatar)
//             CircleAvatar(
//               radius: 16,
//               backgroundColor: AppColor.primaryColor.withOpacity(0.12),
//               backgroundImage: AssetImage(ProjectImages.chatPerson,),
//             )
//           else
//             const SizedBox(width: 32),
//           const SizedBox(width: 8),
//           Flexible(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
//                   padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//                   decoration: BoxDecoration(
//                     color: const Color(0xffF5F5F7),
//                     borderRadius: const BorderRadius.only(
//                       topLeft: Radius.circular(5),
//                       topRight: Radius.circular(5),
//                       bottomRight: Radius.circular(5),
//                       bottomLeft: Radius.circular(5),
//                     ),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         message.text,
//                         style: GoogleFonts.poppins(
//                           color: AppColor.textColor,
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                           height: 1.35,
//                         ),
//                       ),
//                       SizedBox(height: 5,),
//                       Text(
//                         message.timeLabel,
//                         style: GoogleFonts.poppins(
//                           color: AppColor.textColor,
//                           fontSize: 10,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // const SizedBox(height: 4),
//                 // Padding(
//                 //   padding: EdgeInsets.only(left: message.showAvatar ? 0 : 40),
//                 //   child: Text(
//                 //     message.timeLabel,
//                 //     style: GoogleFonts.poppins(
//                 //       color: const Color(0xff9CA3AF),
//                 //       fontSize: 10,
//                 //       fontWeight: FontWeight.w500,
//                 //     ),
//                 //   ),
//                 // ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
