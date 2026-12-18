import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart' hide Config;
import 'package:image_picker/image_picker.dart';
import 'package:stay_prime/tenant_flow/inquiry_chat/controller/inquiry_chat_controller.dart';
import 'package:stay_prime/utils/app_constant.dart';

import '../../../utils/app_color.dart';
import '../../../utils/images.dart';
import '../../chat/controller/tenant_landlord_chat_controller.dart' hide TenantChatMessage;

class InquiryChatScreen extends StatefulWidget {
  const InquiryChatScreen({super.key});

  @override
  State<InquiryChatScreen> createState() => _InquiryChatScreenState();
}

class _InquiryChatScreenState extends State<InquiryChatScreen> {
  // late final InquiryChatController controller;

  InquiryChatController controller = Get.put(InquiryChatController());
  @override
  void initState() {
    super.initState();
    // controller = Get.put(InquiryChatController());
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollEnd());
  }

  void _scrollEnd() {
    if (controller.scrollController.hasClients) {
      controller.scrollController.jumpTo(controller.scrollController.position.maxScrollExtent);
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<InquiryChatController>()) {
      Get.delete<InquiryChatController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: Get.back,
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            // CircleAvatar(
            //   radius: 18,
            //   backgroundImage: AssetImage(c.avatarAsset),
            // ),
            //
            // CircleAvatar(
            //   radius: 20,
            //   backgroundImage: c.avatarAsset != null
            //       ? NetworkImage(c.avatarAsset)
            //       : AssetImage(ProjectImages.personImg) as ImageProvider,
            // ),
            ClipOval(
              child: c.avatarAsset != null && c.avatarAsset!.isNotEmpty
                  ? Image.network(
                c.avatarAsset!,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;

                  return const Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return ClipOval(
                    child: Image.asset(
                      ProjectImages.personImg,
                      fit: BoxFit.cover,
                      width: 40,
                      height: 40,
                    ),
                  );
                },
              )
                  : Image.asset(
                ProjectImages.personImg,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.landlordName,
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  // Row(
                  //   children: [
                  //     Container(
                  //       width: 7,
                  //       height: 7,
                  //       decoration: BoxDecoration(
                  //         color: c.isOnline ? const Color(0xff26FFA4) : Colors.grey,
                  //         shape: BoxShape.circle,
                  //       ),
                  //     ),
                  //     const SizedBox(width: 5),
                  //     Text('Online', style: GoogleFonts.poppins(color: Color(0xff26FFA4), fontSize: 10)),
                  //   ],
                  // ),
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
        //         SvgPicture.asset(ProjectImages.chatVideoCall, width: 18, height: 14,
        //           color: AppColor.whiteColor,),
        //         SizedBox(width: 18,),
        //         SvgPicture.asset(ProjectImages.call, width: 18, height: 14,
        //           color: AppColor.whiteColor,),
        //         SizedBox(width: 15,),
        //         Icon(Icons.more_vert,color: AppColor.whiteColor,size: 25,),
        //       ],
        //     ),
        //   )
        // ],
      ),
      body: Column(
        children: [
          controller.whichCall=='msgList'?
          SizedBox():
          _propertyContextCard(c),
          Expanded(
            child: Obx(
                  () => ListView(
                controller: c.scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: Color(0xffF5F5F8)
                        // border: Border.all(color: const Color(0xffF5F5F8)),
                      ),
                      child: Text('Today', style: GoogleFonts.poppins(fontSize: 11,
                          color: AppColor.blackColor,
                          fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...c.messages.map((m) => _bubble(context, m)),
                ],
              ),
            ),
          ),
          _inputBar(c),
          Obx(
                () => c.showEmoji.value
                ? SizedBox(
              height: 300,
              child: EmojiPicker(
                textEditingController: c.messageController,
                config:  Config(
                  height: 256,
                  checkPlatformCompatibility: true,
                  viewOrderConfig: const ViewOrderConfig(),
                  emojiViewConfig: EmojiViewConfig(
                    emojiSizeMax: 28 *
                        (foundation.defaultTargetPlatform ==
                            TargetPlatform.iOS
                            ? 1.2
                            : 1.0),
                  ),
                  skinToneConfig: const SkinToneConfig(),
                  categoryViewConfig: const CategoryViewConfig(),
                  bottomActionBarConfig: const BottomActionBarConfig(),
                  searchViewConfig: const SearchViewConfig(),
                ),
              ),
            )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _propertyContextCard(InquiryChatController c) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
      // padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: AppColor.blackColor.withOpacity(0.1),
                blurRadius: 3,
                offset: Offset(5, 3)
            )
          ]
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Row(
        children: [
          if (c.imageAsset.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.network(c.imageAsset, width: 95, height: 70, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    color: Colors.grey.shade200,
                    height: 70,width: 95,
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 25,
                        color: Colors.grey,
                      ),
                    ),
                  );
                },

              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.propertyTitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600,color: AppColor.textColor)),
                Row(
                  children: [
                    SvgPicture.asset(ProjectImages.location,color: AppColor.textColor,width: 12,height: 12,),
                    SizedBox(width: 5,),
                    Expanded(
                      child: Text(c.address, maxLines: 1, overflow: TextOverflow.ellipsis, style:
                      GoogleFonts.poppins(fontSize: 10, color:  AppColor.textColor,fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
                SizedBox(height: 5,),
                Row(
                  children: [
                    SvgPicture.asset(ProjectImages.shortDay,color: AppColor.textColor,width: 10,height: 10,),
                    SizedBox(width: 5,),
                    Text("Move-in: ${c.checkIn}",
                        style: GoogleFonts.poppins(fontSize: 9, color: AppColor.textColor, fontWeight: FontWeight.w600)),
                  ],
                ),
                Row(
                  children: [
                    SvgPicture.asset(ProjectImages.leaseType,color: AppColor.textColor,width: 10,height: 10,),
                    SizedBox(width: 5,),
                    Text("Booking ID: HL- 2026-05-26-00123",
                        style: GoogleFonts.poppins(fontSize: 9, color: AppColor.textColor, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context, TenantChatMessage m) {

    if (m.isSystem) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffF4F7FF),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(ProjectImages.right,width: 17,height: 17,),
                SizedBox(width: 5,),
                // ✅ Image (local ya network)
                if (m.localImage != null || (m.imageUrl != null && m.imageUrl!.isNotEmpty))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: m.localImage != null
                          ? Image.file(
                        m.localImage!,
                        width: 180,
                        height: 180,
                        fit: BoxFit.cover,
                      )
                          : Image.network(
                        AppConstant.imageUrl + m.imageUrl.toString(),
                        width: 180,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 180,
                          height: 180,
                          color: Colors.white24,
                          child: const Icon(Icons.broken_image, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                if (m.text.isNotEmpty)
                Text(
                  m.text,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 11,
                      height: 2,
                      color: AppColor.primaryColor, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (m.isMe) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                decoration: BoxDecoration(
                  color: AppColor.primaryColor,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // ✅ Image (local ya network)
                    if (m.localImage != null || (m.imageUrl != null && m.imageUrl!.isNotEmpty))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: m.localImage != null
                              ? Image.file(
                            m.localImage!,
                            width: 180,
                            height: 180,
                            fit: BoxFit.cover,
                          )
                              : Image.network(
                            AppConstant.imageUrl + m.imageUrl.toString(),
                            width: 180,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 180,
                              height: 180,
                              color: Colors.white24,
                              child: const Icon(Icons.broken_image, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    if (m.text.isNotEmpty)
                    Text(m.text, style: GoogleFonts.poppins(fontWeight: FontWeight.w500,
                        color:AppColor.whiteColor, fontSize: 11, height: 1.35)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(m.timeLabel, style: GoogleFonts.poppins(color: AppColor.whiteColor, fontSize: 9)),
                        const SizedBox(width: 4),
                        Icon(Icons.done_all, color: AppColor.whiteColor, size: 14),
                      ],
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
          if (m.showAvatar)
            ClipOval(
              child: controller.avatarAsset != null &&
                  controller.avatarAsset.isNotEmpty
                  ? Image.network(
                controller.avatarAsset,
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
            )
            // CircleAvatar(
            //   radius: 16,
            //   backgroundImage: controller.avatarAsset != null
            //       ? NetworkImage(controller.avatarAsset)
            //       : AssetImage(ProjectImages.personImg) as ImageProvider,
            // )
          // if (m.showAvatar)
          //   CircleAvatar(radius: 16, backgroundImage: AssetImage(controller.avatarAsset))
          else
            const SizedBox(width: 32),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                // color: const Color(0xffF3F4F6),
                color: AppColor.whiteColor,
                boxShadow: [
                  BoxShadow(
                      color: AppColor.blackColor.withOpacity(0.1),
                      blurRadius: 4,
                      offset: Offset(5, 3)
                  )
                ],
                borderRadius: BorderRadius.circular(7),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.text, style: GoogleFonts.poppins(fontSize: 11, height: 1.35
                      ,color: AppColor.textColor,fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.done_all, color: AppColor.textColor , size: 14),
                      const SizedBox(width: 4),
                      Text(m.timeLabel, style: GoogleFonts.poppins(fontSize: 9, color: AppColor.textColor)),
                    ],
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _inputBar(InquiryChatController c) {
  //   return SafeArea(
  //     top: false,
  //     child: Padding(
  //       padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
  //       child: Row(
  //         children: [
  //           // Container(
  //           //   width: 40,height: 40,
  //           //     decoration: BoxDecoration(
  //           //       shape: BoxShape.circle,
  //           //       color: Color(0xfff4f7ff)
  //           //     ),
  //           //     child: Icon(Icons.add, color: AppColor.primaryColor, size: 26)),
  //           GestureDetector(
  //             onTap: () => _showImagePickerSheet(context, controller),
  //             child: SvgPicture.asset(ProjectImages.addDcoChat, width: 40, height: 40),
  //           ),
  //           const SizedBox(width: 8),
  //           Expanded(
  //             child: TextField(
  //               controller: c.messageController,
  //               cursorColor: AppColor.primaryColor,
  //               decoration: InputDecoration(
  //                 hintText: 'Type a message...',
  //                 hintStyle: GoogleFonts.poppins(fontSize: 12, color: const Color(0xff797B7D),fontWeight: FontWeight.w500),
  //                 filled: true,
  //                 fillColor: const Color(0xffF4F7FF),
  //                 contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  //                 suffixIcon:
  //                 GestureDetector(
  //                   onTap: () {
  //                     if (c.showEmoji.value) {
  //                       c.showEmoji.value = false;
  //                       FocusScope.of(context).requestFocus(c.focusNode);
  //                     } else {
  //                       FocusScope.of(context).unfocus();
  //                       c.showEmoji.value = true;
  //                     }
  //                   },
  //                   child: Padding(
  //                     padding: const EdgeInsets.all(15.0),
  //                     child: SvgPicture.asset(
  //                       ProjectImages.emoji,
  //                       width: 14,
  //                       height: 14,
  //                     ),
  //                   ),
  //                 ),
  //
  //                 /*Padding(
  //                   padding: const EdgeInsets.all(15.0),
  //                   child: SvgPicture.asset(ProjectImages.emoji,width: 14,height: 14,),
  //                 ),*/
  //                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
  //               ),
  //               onTap: () {
  //                 c.showEmoji.value = false;
  //               },
  //               onSubmitted: (_) => c.sendMessage(),
  //             ),
  //           ),
  //           const SizedBox(width: 8),
  //           Material(
  //             color: AppColor.primaryColor,
  //             shape: const CircleBorder(),
  //             child: InkWell(
  //               onTap: c.sendMessage,
  //               customBorder: const CircleBorder(),
  //               child:  SvgPicture.asset(ProjectImages.sendMsgNew,width: 40,height: 40,),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  Widget _inputBar(InquiryChatController c) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showImagePickerSheet(context, c),
                  child: SvgPicture.asset(ProjectImages.addDcoChat, width: 40, height: 40),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: c.messageController,
                    cursorColor: AppColor.primaryColor,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: GoogleFonts.poppins(fontSize: 12, color: const Color(0xff797B7D), fontWeight: FontWeight.w500),
                      filled: true,
                      fillColor: const Color(0xffF4F7FF),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          if (c.showEmoji.value) {
                            c.showEmoji.value = false;
                            FocusScope.of(context).requestFocus(c.focusNode);
                          } else {
                            FocusScope.of(context).unfocus();
                            c.showEmoji.value = true;
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: SvgPicture.asset(ProjectImages.emoji, width: 14, height: 14),
                        ),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    ),
                    onTap: () => c.showEmoji.value = false,
                    onSubmitted: (_) => c.sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: AppColor.primaryColor,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: c.sendMessage,
                    customBorder: const CircleBorder(),
                    child: SvgPicture.asset(ProjectImages.sendMsgNew, width: 40, height: 40),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showImagePickerSheet(BuildContext context, InquiryChatController c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.camera_alt_outlined, color: AppColor.primaryColor),
                  title: Text('Camera', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                  onTap: () {
                    Navigator.pop(ctx);
                    c.pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_library_outlined, color: AppColor.primaryColor),
                  title: Text('Gallery', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                  onTap: () {
                    Navigator.pop(ctx);
                    c.pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
