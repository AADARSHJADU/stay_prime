import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/message/screen/message_chat_screen.dart';
import 'package:stay_prime/landlord_flow/message/controller/message_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../tenant_flow/bottom_chat/controller/tenant_message_list_controller.dart';
import '../../inquiries/screen/chat_screen.dart';

class MessageScreen extends StatelessWidget {
  MessageScreen({super.key});

  final MessageController controller = Get.put(MessageController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Message',
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'All Your Conversations',
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.more_vert,
                      color: AppColor.blackColor,
                      size: 22,
                    ),
                    onPressed: () {},
                    // onPressed: controller.onMoreMenu,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 5),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54.withOpacity(0.2),
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                // elevation: 1,
                // shadowColor: AppColor.blackColor,
                // color: AppColor.whiteColor,
                // shape: RoundedRectangleBorder(
                //     borderRadius: BorderRadius.circular(5)
                // ),
                child: TextField(
                  controller: controller.searchController,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColor.textColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search by name',
                    hintStyle: GoogleFonts.poppins(
                      color: Color(0xff696D8B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(15),
                      child: SvgPicture.asset(
                        ProjectImages.search,
                        color: Color(0xff696D8B),
                        width: 13,
                        height: 13,
                      ),
                    ),
                    filled: true,
                    fillColor: AppColor.whiteColor,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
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
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 40,
              child: Obx(
                () => ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: MessageFilterTab.values.map((tab) {
                    final selected = controller.selectedTab.value == tab;
                    final label = controller.tabLabel(tab);
                    final count = controller.countFor(tab);
                    final countText = tab == MessageFilterTab.archived
                        ? label
                        : label;
                        // : '$label($count)';
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => controller.selectTab(tab),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColor.primaryColor
                                    : AppColor.whiteColor,
                                borderRadius: BorderRadius.circular(5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black54.withOpacity(0.2),
                                    blurRadius: 3,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                                // boxShadow:[
                                //   BoxShadow(
                                //     color: Colors.black12,
                                //     blurRadius: 7,
                                //     offset: Offset(5, 3)
                                //   )
                                // ],
                                // border: Border.all(
                                //   color: selected ? AppColor.primaryColor : AppColor.greyColor.withOpacity(0.5)
                                // ),
                              ),
                              child: Center(
                                child: Text(
                                  countText,
                                  style: GoogleFonts.poppins(
                                    color: selected
                                        ? Colors.white
                                        : AppColor.textColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 5),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 15),
            // ListView mein — MessageConversation ki jagah TenantChatListItem

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.allChats.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                      strokeWidth: 3,
                    ),
                  );
                }

                final list = controller.filteredConversations;

                // Common RefreshIndicator wrapper for both empty & non-empty states
                return RefreshIndicator(
                  strokeWidth: 3,
                  color: AppColor.primaryColor,
                  displacement: 20, // <-- upar shift karne ke liye (default 40)
                  onRefresh: () => controller.fetchChatList(isRefresh: true),
                  child: list.isEmpty
                      ? ListView(
                    // AlwaysScrollableScrollPhysics zaroori hai taaki
                    // empty/short content pe bhi pull-to-refresh chale
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: Center(
                          child: Text(
                            'No conversations found',
                            style: GoogleFonts.poppins(
                              color: AppColor.greyColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                      : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: controller.scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount:
                    list.length +
                        (controller.isPaginationLoading.value ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      if (index == list.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColor.primaryColor,
                              strokeWidth: 3,
                            ),
                          ),
                        );
                      }
                      final item = list[index];
                      return _ConversationCard(
                        item: item,
                        onTap: () async {
                          await Get.to(
                                () => const ChatScreen(),
                            arguments: {
                              'name': item.name,
                              'image': item.avatarUrl,
                              'enquiryId': item.enquiryId,
                              'isOnline': item.isOnline,
                              'userId': item.interlocutorId,
                              'listingId': item.listingId,
                              'propertyTitle': item.propertyTitle,
                              'address': item.address,
                              'imageAsset': item.propertyImageUrl,
                              'purpose': item.purpose,
                              'salePrice': item.salePrice,
                              'currency': item.currency,
                              'city': item.city,
                              'state': item.state,
                              'country': item.country,
                              'listingCode': item.listingCode,
                            },
                          );
                          // Wapas aane ke baad list refresh
                          controller.fetchChatList(isRefresh: true);
                        },
                      );
                    },
                  ),
                );
              }),
            ),
           ///working code without refresh indicator
            /* Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.allChats.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                      strokeWidth: 3,
                    ),
                  );
                }
                final list = controller.filteredConversations;
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'No conversations found',
                      style: GoogleFonts.poppins(
                        color: AppColor.greyColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }
                return RefreshIndicator(
                  strokeWidth: 3,
                  color: AppColor.primaryColor,
                  onRefresh: () => controller.fetchChatList(isRefresh: true),
                  child: ListView.separated(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount:
                        list.length +
                        (controller.isPaginationLoading.value ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      if (index == list.length) {
                        return Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColor.primaryColor,
                              strokeWidth: 3,
                            ),
                          ),
                        );
                      }
                      final item = list[index];
                      return _ConversationCard(
                        item: item,
                        // onTap: () {
                        //   Get.to(
                        //     () => const ChatScreen(),
                        //     arguments: {
                        //       'name': item.name,
                        //       'image': item.avatarUrl,
                        //       'enquiryId': item.enquiryId,
                        //       'isOnline': item.isOnline,
                        //     },
                        //   );
                        // },
                        onTap: () async {
                          await Get.to(
                                () => const ChatScreen(),
                            arguments: {
                              'name': item.name,
                              'image': item.avatarUrl,
                              'enquiryId': item.enquiryId,
                              'isOnline': item.isOnline,
                              'userId': item.interlocutorId,
                              'listingId': item.listingId,
                              'propertyTitle': item.propertyTitle,
                              'address': item.address,
                              'imageAsset': item.propertyImageUrl,
                              'purpose': item.purpose,
                              'salePrice': item.salePrice,
                              'currency': item.currency,
                              'city': item.city,
                              'state': item.state,
                              'country': item.country,
                              'listingCode': item.listingCode,
                            },
                          );
                          // Wapas aane ke baad list refresh
                          controller.fetchChatList(isRefresh: true);
                        },
                      );
                    },
                  ),
                );
              }),
            ),*/
            // Expanded(
            //   child: Obx(() {
            //     final list = controller.filteredConversations;
            //     if (list.isEmpty) {
            //       return Center(
            //         child: Text(
            //           'No conversations found',
            //           style: GoogleFonts.poppins(
            //             color: AppColor.greyColor,
            //             fontSize: 14,
            //             fontWeight: FontWeight.w500,
            //           ),
            //         ),
            //       );
            //     }
            //     return ListView.separated(
            //       padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            //       itemCount: list.length,
            //       separatorBuilder: (_, __) => const SizedBox(height: 10),
            //       itemBuilder: (_, index) {
            //         final conv = list[index];
            //         return _ConversationCard(
            //           conversation: conv,
            //           onTap: () {
            //             Get.to(
            //               () => const MessageChatScreen(),
            //               arguments: {
            //                 'name': conv.name,
            //                 'propertyTitle': conv.propertyTitle,
            //                 'isOnline': conv.isOnline,
            //               },
            //             );
            //           },
            //         );
            //       },
            //     );
            //   }),
            // ),
          ],
        ),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({required this.item, required this.onTap});

  final TenantChatListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black54.withOpacity(0.2),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColor.primaryColor.withOpacity(0.1),
              backgroundImage: item.avatarUrl.isNotEmpty
                  ? NetworkImage(item.avatarUrl) as ImageProvider
                  : AssetImage(ProjectImages.chatPerson),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            item.timeLabel,
                            style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          SvgPicture.asset(
                            ProjectImages.bhkMsg,
                            width: 12,
                            height: 12,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.propertyTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (item.purpose == 'sale')
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColor.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'FOR SALE',
                                style: GoogleFonts.poppins(
                                  color: AppColor.primaryColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        item.lastMessage,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                  // Unread badge
                  if (item.unreadCount > 0)
                    Positioned(
                      right: 5,
                      bottom: 27,
                      child: Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          item.unreadCount > 99 ? '99+' : '${item.unreadCount}',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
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

// class _ConversationCard extends StatelessWidget {
//   const _ConversationCard({
//     required this.conversation,
//     required this.onTap,
//   });
//
//   final MessageConversation conversation;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(10),
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColor.whiteColor,
//           borderRadius: BorderRadius.circular(10),
//           // border: Border.all(color: const Color(0xffE5E7EB)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black54.withOpacity(0.2),
//               blurRadius: 3,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               CircleAvatar(
//                 radius: 24,
//                 backgroundColor: AppColor.primaryColor.withOpacity(0.1),
//                 backgroundImage: AssetImage(ProjectImages.chatPerson),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Stack(
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 conversation.name,
//                                 style: GoogleFonts.poppins(
//                                   color: AppColor.textColor,
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ),
//                             Text(
//                               conversation.timeAgo,
//                               style: GoogleFonts.poppins(
//                                 color: AppColor.textColor,
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 4),
//                         Row(
//                           children: [
//                             SvgPicture.asset(ProjectImages.bhkMsg, width: 12, height: 12),
//                             const SizedBox(width: 4),
//                             Expanded(
//                               child: Text(
//                                 conversation.propertyTitle,
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: GoogleFonts.poppins(
//                                   color: AppColor.textColor,
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 15),
//                         // if (conversation.unreadCount > 0) ...[
//                         //   const SizedBox(width: 8),
//                         //   Align(
//                         //     alignment: AlignmentGeometry.topRight,
//                         //     child: Container(
//                         //       width: 22,
//                         //       height: 22,
//                         //       alignment: Alignment.center,
//                         //       decoration: BoxDecoration(
//                         //         color: AppColor.primaryColor,
//                         //         shape: BoxShape.circle,
//                         //       ),
//                         //       child: Text(
//                         //         '${conversation.unreadCount}',
//                         //         style: GoogleFonts.poppins(
//                         //           color: Colors.white,
//                         //           fontSize: 9,
//                         //           fontWeight: FontWeight.w500,
//                         //         ),
//                         //       ),
//                         //     ),
//                         //   ),
//                         // ],
//                         // const SizedBox(height: 8),
//                         Text(
//                           conversation.snippet,
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                           style: GoogleFonts.poppins(
//                             color:AppColor.textColor,
//                             fontSize: 11,
//                             fontWeight: FontWeight.w500,
//                             height: 1.3,
//                           ),
//                         ),
//                       ],
//                     ),
//                     Positioned(
//                       right: 5,
//                       bottom: 27,
//                       child:
//                        // (conversation.unreadCount > 0) ...[
//                        //  const SizedBox(width: 8),
//                       conversation.unreadCount > 0 ?
//                         Align(
//                           alignment: AlignmentGeometry.topRight,
//                           child: Container(
//                             width: 22,
//                             height: 22,
//                             alignment: Alignment.center,
//                             decoration: BoxDecoration(
//                               color: AppColor.primaryColor,
//                               shape: BoxShape.circle,
//                             ),
//                             child: Text(
//                               '${conversation.unreadCount}',
//                               style: GoogleFonts.poppins(
//                                 color: Colors.white,
//                                 fontSize: 9,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                         ):SizedBox(),
//                       // ],
//
//                     )
//                   ],
//                 ),
//               ),
//
//             ],
//           ),
//         ),
//     );
//   }
// }
