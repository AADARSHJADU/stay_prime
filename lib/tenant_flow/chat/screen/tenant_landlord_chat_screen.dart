import 'dart:io';

import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart' hide Config;
import 'package:stay_prime/common/widgets/secure_chat_attachment.dart';
import 'package:stay_prime/tenant_flow/chat/controller/tenant_landlord_chat_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

import '../../../tenant_flow/inquiry_chat/model/get_all_message_chat_model.dart';

class TenantLandlordChatScreen extends StatefulWidget {
  const TenantLandlordChatScreen({super.key});

  @override
  State<TenantLandlordChatScreen> createState() =>
      _TenantLandlordChatScreenState();
}

class _TenantLandlordChatScreenState extends State<TenantLandlordChatScreen> {
  late final TenantLandlordChatController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(TenantLandlordChatController());
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollEnd());
  }

  void _scrollEnd() {
    if (controller.scrollController.hasClients) {
      controller.scrollController.jumpTo(
        controller.scrollController.position.maxScrollExtent,
      );
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<TenantLandlordChatController>()) {
      Get.delete<TenantLandlordChatController>();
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
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18,
          ),
          onPressed: Get.back,
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            // CircleAvatar(
            // radius: 18,
            // backgroundImage: NetworkImage(c.avatarAsset),
            // ),
            ClipOval(
              child: c.avatarAsset != null && c.avatarAsset.isNotEmpty
                  ? Image.network(
                      c.avatarAsset,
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
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.landlordName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: c.isOnline.value
                                ? const Color(0xff26FFA4)
                                : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Obx(
                        () => Text(
                          c.isOnline.value ? 'Online' : 'Offline',
                          style: GoogleFonts.poppins(
                            color: c.isOnline.value
                                ? const Color(0xff26FFA4)
                                : Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      // Container(
                      //   width: 7,
                      //   height: 7,
                      //   decoration: BoxDecoration(
                      //     color: c.isOnline.value ? const Color(0xff26FFA4) : Colors.grey,
                      //     shape: BoxShape.circle,
                      //   ),
                      // ),
                      // const SizedBox(width: 5),
                      // Text( c.isOnline.value ? 'Online' : 'Offline',
                      //     style: GoogleFonts.poppins(color: c.isOnline.value ? const Color(0xff26FFA4) : Colors.white70, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        // actions: [
        // Padding(
        //   padding: const EdgeInsets.only(right: 15),
        //   child: Row(
        //     children: [
        //       SvgPicture.asset(ProjectImages.chatVideoCall, width: 18, height: 14,
        //         color: AppColor.whiteColor,),
        //       SizedBox(width: 18,),
        //       SvgPicture.asset(ProjectImages.call, width: 18, height: 14,
        //         color: AppColor.whiteColor,),
        //       SizedBox(width: 15,),
        //       Icon(Icons.more_vert,color: AppColor.whiteColor,size: 25,),
        //     ],
        //   ),
        // )
        // ],
      ),
      body: Column(
        children: [
          if (controller.purpose == 'sale')
            _salePropertyContextCard(c)
          else if (controller.whichCall != 'msgList')
            _propertyContextCard(c),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value && c.getAllMessages.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                controller: c.scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: Color(0xffF5F5F8),
                        // border: Border.all(color: const Color(0xffF5F5F8)),
                      ),
                      child: Text(
                        'Today',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColor.blackColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...c.getAllMessages.map((item) {
                    final isMe = item.senderId == c.myUserId.value;
                    return _bubble(
                      context,
                      item,
                      isMe,
                      c.formatTime(item.createdAt),
                    );
                  }),
                ],
              );
            }),
          ),
          // Expanded(
          //   child: Obx(
          //     () => ListView(
          //       controller: c.scrollController,
          //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          //       children: [
          //         Center(
          //           child: Container(
          //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          //             decoration: BoxDecoration(
          //               borderRadius: BorderRadius.circular(3),
          //               color: Color(0xffF5F5F8)
          //               // border: Border.all(color: const Color(0xffF5F5F8)),
          //             ),
          //             child: Text('Today', style: GoogleFonts.poppins(fontSize: 11,
          //                 color: AppColor.blackColor,
          //                 fontWeight: FontWeight.w500)),
          //           ),
          //         ),
          //         const SizedBox(height: 12),
          //         ...c.getAllMessages.map((item) {
          //           final isMe = item.senderId == c.myUserId.value;
          //           return _bubble(context, item, isMe, c.formatTime(item.createdAt));
          //         }),
          //         // ...c.messages.map((m) => _bubble(context, m)),
          //       ],
          //     ),
          //   ),
          // ),
          _inputBar(c),
          Obx(
            () => c.showEmoji.value
                ? SizedBox(
                    height: 300,
                    child: EmojiPicker(
                      textEditingController: c.messageController,
                      config: Config(
                        height: 256,
                        checkPlatformCompatibility: true,
                        viewOrderConfig: const ViewOrderConfig(),
                        emojiViewConfig: EmojiViewConfig(
                          emojiSizeMax:
                              28 *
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

  Widget _salePropertyContextCard(TenantLandlordChatController c) {
    final locParts = [c.city, c.state, c.country]
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final locationText =
        c.address.isNotEmpty ? c.address : locParts.join(', ');
    final priceText = c.salePrice != null && c.salePrice! > 0
        ? ListingUtils.formatPriceNumber(c.salePrice!, currency: c.currency)
        : '';

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 3,
            offset: const Offset(5, 3),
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
                      width: 82,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 82,
                        height: 64,
                        color: AppColor.greyColor,
                        child: Icon(Icons.home_work_outlined,
                            color: AppColor.whiteColor),
                      ),
                    )
                  : Image.asset(
                      c.imageAsset,
                      width: 82,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 82,
                        height: 64,
                        color: AppColor.greyColor,
                        child: Icon(Icons.home_work_outlined,
                            color: AppColor.whiteColor),
                      ),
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
                const SizedBox(height: 4),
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
                if (locationText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      SvgPicture.asset(
                        ProjectImages.location,
                        color: AppColor.textColor,
                        width: 11,
                        height: 11,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          locationText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColor.textColor,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _propertyContextCard(TenantLandlordChatController c) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      // padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 3,
            offset: Offset(5, 3),
          ),
        ],
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Row(
        children: [
          if (c.imageAsset.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child:
              (c.imageAsset?.startsWith('http') ?? false)
                  ?
              Image.network(
                c.imageAsset,
                width: 95,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(color: AppColor.greyColor),
                    child: Padding(
                      padding: const EdgeInsets.all(11.0),
                      child: Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: AppColor.whiteColor,
                      ),
                    ),
                  );
                },
              ) :
              Image.asset(
                c.imageAsset,
                width: 95,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(color: AppColor.greyColor),
                    child: Padding(
                      padding: const EdgeInsets.all(11.0),
                      child: Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: AppColor.whiteColor,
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
                Text(
                  c.propertyTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      ProjectImages.location,
                      color: AppColor.textColor,
                      width: 12,
                      height: 12,
                    ),
                    SizedBox(width: 5),
                    Text(
                      c.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColor.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Row(
                  children: [
                    SvgPicture.asset(
                      ProjectImages.shortDay,
                      color: AppColor.textColor,
                      width: 10,
                      height: 10,
                    ),
                    SizedBox(width: 5),
                    Text(
                      "Move-in: ${c.checkIn}",
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColor.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      ProjectImages.leaseType,
                      color: AppColor.textColor,
                      width: 10,
                      height: 10,
                    ),
                    SizedBox(width: 5),
                    Text(
                      "Booking ID: HL- 2026-05-26-00123",
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: AppColor.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /* Widget _bubble(BuildContext context, Items m, bool isMe, String timeLabel) {
    if (isMe) {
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
                    Text(m.content ?? '',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            color: AppColor.whiteColor,
                            fontSize: 11,
                            height: 1.35)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(timeLabel,
                            style: GoogleFonts.poppins(
                                color: AppColor.whiteColor, fontSize: 9)),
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

    // Landlord side (left)
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundImage: controller.avatarAsset.isNotEmpty
                ? NetworkImage(controller.avatarAsset) as ImageProvider
                : AssetImage(ProjectImages.personImg),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColor.whiteColor,
                boxShadow: [
                  BoxShadow(
                      color: AppColor.blackColor.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(5, 3))
                ],
                borderRadius: BorderRadius.circular(7),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.content ?? '',
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          height: 1.35,
                          color: AppColor.textColor,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.done_all, color: AppColor.textColor, size: 14),
                      const SizedBox(width: 4),
                      Text(timeLabel,
                          style: GoogleFonts.poppins(
                              fontSize: 9, color: AppColor.textColor)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }*/
  // Widget _bubble(BuildContext context, TenantChatMessage m) {
  //   if (m.isSystem) {
  //     return Padding(
  //       padding: const EdgeInsets.only(bottom: 12),
  //       child: Center(
  //         child: Container(
  //           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //           decoration: BoxDecoration(
  //             color: const Color(0xffF4F7FF),
  //             borderRadius: BorderRadius.circular(7),
  //           ),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               SvgPicture.asset(ProjectImages.right,width: 17,height: 17,),
  //               SizedBox(width: 5,),
  //               Text(
  //                 m.text,
  //                 textAlign: TextAlign.center,
  //                 maxLines: 2,
  //                 overflow: TextOverflow.ellipsis,
  //                 style: GoogleFonts.poppins(fontSize: 11,
  //                     height: 2,
  //                     color: AppColor.primaryColor, fontWeight: FontWeight.w500),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     );
  //   }
  //
  //   if (m.isMe) {
  //     return Padding(
  //       padding: const EdgeInsets.only(bottom: 12),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         children: [
  //           Flexible(
  //             child: Container(
  //               padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
  //               decoration: BoxDecoration(
  //                 color: AppColor.primaryColor,
  //                 borderRadius: BorderRadius.circular(7),
  //               ),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.end,
  //                 children: [
  //                   Text(m.text, style: GoogleFonts.poppins(fontWeight: FontWeight.w500,
  //                       color:AppColor.whiteColor, fontSize: 11, height: 1.35)),
  //                   const SizedBox(height: 4),
  //                   Row(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: [
  //                       Text(m.timeLabel, style: GoogleFonts.poppins(color: AppColor.whiteColor, fontSize: 9)),
  //                       const SizedBox(width: 4),
  //                        Icon(Icons.done_all, color: AppColor.whiteColor, size: 14),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  //
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 12),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         if (m.showAvatar)
  //           CircleAvatar(radius: 16, backgroundImage: AssetImage(controller.avatarAsset))
  //         else
  //           const SizedBox(width: 32),
  //         const SizedBox(width: 8),
  //         Flexible(
  //           child: Container(
  //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  //             decoration: BoxDecoration(
  //               // color: const Color(0xffF3F4F6),
  //               color: AppColor.whiteColor,
  //               boxShadow: [
  //                 BoxShadow(
  //                   color: AppColor.blackColor.withOpacity(0.1),
  //                   blurRadius: 4,
  //                   offset: Offset(5, 3)
  //                 )
  //               ],
  //               borderRadius: BorderRadius.circular(7),
  //             ),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(m.text, style: GoogleFonts.poppins(fontSize: 11, height: 1.35
  //                     ,color: AppColor.textColor,fontWeight: FontWeight.w500)),
  //                 const SizedBox(height: 4),
  //                 Row(
  //                   children: [
  //                     Icon(Icons.done_all, color: AppColor.textColor , size: 14),
  //                     const SizedBox(width: 4),
  //                     Text(m.timeLabel, style: GoogleFonts.poppins(fontSize: 9, color: AppColor.textColor)),
  //                   ],
  //                 ),
  //
  //               ],
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _bubble(BuildContext context, Items m, bool isMe, String timeLabel) {
    // ─── Unified: optimistic local path YA server se aaya path — dono handle ───
    String? resolvedAttachmentPath() {
      final local = m.attachment ?? '';
      if (local.isNotEmpty) return local;

      final fromApi = m.attachmentUrl ?? '';
      if (fromApi.isNotEmpty) return fromApi;

      return null;
    }

    final attachmentPath = resolvedAttachmentPath();
    final hasAttachment = attachmentPath != null;

    Widget attachmentWidget() {
      return SecureChatAttachment(
        enquiryId: controller.enquiryId,
        messageId: m.id?.toString() ?? '',
        attachmentUrl: m.attachmentUrl,
        attachmentType: m.attachmentType,
        localPath: m.attachment,
        isMe: isMe,
      );
    }

    if (isMe) {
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
                    if (hasAttachment) ...[
                      attachmentWidget(),
                      const SizedBox(height: 6),
                    ],
                    if ((m.content ?? '').isNotEmpty)
                      Text(
                        m.content ?? '',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          color: AppColor.whiteColor,
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timeLabel,
                          style: GoogleFonts.poppins(
                            color: AppColor.whiteColor,
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.done_all,
                          color: AppColor.whiteColor,
                          size: 14,
                        ),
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

    // Landlord side — same pattern, attachmentWidget() add karo content ke upar
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CircleAvatar(
          //   radius: 16,
          //   backgroundImage: controller.avatarAsset.isNotEmpty
          //       ? NetworkImage(controller.avatarAsset) as ImageProvider
          //       : AssetImage(ProjectImages.personImg),
          // ),
          ClipOval(
            child:
                controller.avatarAsset != null &&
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
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColor.whiteColor,
                boxShadow: [
                  BoxShadow(
                    color: AppColor.blackColor.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(5, 3),
                  ),
                ],
                borderRadius: BorderRadius.circular(7),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasAttachment) ...[
                    attachmentWidget(),
                    const SizedBox(height: 6),
                  ],
                  if ((m.content ?? '').isNotEmpty)
                    Text(
                      m.content ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        height: 1.35,
                        color: AppColor.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.done_all, color: AppColor.textColor, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        timeLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: AppColor.textColor,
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
    );
  }

  Widget _inputBar(TenantLandlordChatController c) {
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // ── Selected image preview ──
          Obx(() {
            final img = c.selectedImage.value;
            if (img == null) return const SizedBox();
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        img,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: -8,
                      right: -8,
                      child: GestureDetector(
                        onTap: c.removeSelectedImage,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () =>
                      _showAttachmentSheet(c), // 👈 tap karne par sheet khulegi
                  child: SvgPicture.asset(
                    ProjectImages.addDcoChat,
                    width: 40,
                    height: 40,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: c.messageController,
                    cursorColor: AppColor.primaryColor,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xff797B7D),
                        fontWeight: FontWeight.w500,
                      ),
                      filled: true,
                      fillColor: const Color(0xffF4F7FF),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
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
                          child: SvgPicture.asset(
                            ProjectImages.emoji,
                            width: 14,
                            height: 14,
                          ),
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onTap: () => c.showEmoji.value = false,
                    onSubmitted: (_) => c.sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Obx(
                  () => Material(
                    color: AppColor.primaryColor,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: c.isSending.value ? null : c.sendMessage,
                      customBorder: const CircleBorder(),
                      child: c.isSending.value
                          ? const Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : SvgPicture.asset(
                              ProjectImages.sendMsgNew,
                              width: 40,
                              height: 40,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    });
  }

  // ─── Camera / Gallery choose karne ki bottom sheet ──────────────────
  void _showAttachmentSheet(TenantLandlordChatController c) {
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

  /* Widget _inputBar(TenantLandlordChatController c) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            SvgPicture.asset(ProjectImages.addDcoChat,width: 40,height: 40,),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: c.messageController,
                cursorColor: AppColor.primaryColor,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: GoogleFonts.poppins(fontSize: 12, color: const Color(0xff797B7D),fontWeight: FontWeight.w500),
                  filled: true,
                  fillColor: const Color(0xffF4F7FF),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  suffixIcon:
                  GestureDetector(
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
                      child: SvgPicture.asset(
                        ProjectImages.emoji,
                        width: 14,
                        height: 14,
                      ),
                    ),
                  ),
                  */ /*Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: SvgPicture.asset(ProjectImages.emoji,width: 14,height: 14,),
                  ),*/ /*
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
                onTap: () {
                  c.showEmoji.value = false;
                },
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
                child:  SvgPicture.asset(ProjectImages.sendMsgNew,width: 40,height: 40,),
              ),
            ),
          ],
        ),
      ),
    );
  }*/
}
