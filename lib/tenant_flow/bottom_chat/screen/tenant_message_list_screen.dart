import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/bottom_chat/controller/tenant_message_list_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

class TenantMessageListScreen extends StatelessWidget {
  TenantMessageListScreen({super.key});

  final TenantMessageListController controller =
      Get.isRegistered<TenantMessageListController>()
          ? Get.put(TenantMessageListController())
          // ? Get.find<TenantMessageListController>()
          : Get.put(TenantMessageListController(),);
          // : Get.put(TenantMessageListController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Chats',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColor.blackColor,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _searchField(c),
          ),
          const SizedBox(height: 12),
          _filterChips(c),
          // ListView mein scrollController add karo aur pagination loader lagao
          Expanded(
            child: Obx(() {
              if (c.isLoading.value && c.allChats.isEmpty) {
                return Center(child: CircularProgressIndicator(
                  color: AppColor.primaryColor,
                  strokeWidth: 3,
                ));

              }
              final chats = c.filteredChats;
              // if (chats.isEmpty) {
              //   return Center(
              //     child: Text('No chats found',
              //         style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xff7E7E7E))),
              //   );
              // }
              return RefreshIndicator(
                onRefresh: () => c.fetchChatList(isRefresh: true),
                strokeWidth: 2,
                color: AppColor.primaryColor,
                child: chats.isEmpty
                    ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: Center(
                        child: Text(
                          "No chats found",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color:Color(0xff7E7E7E)
                          ),
                        ),
                      ),
                    ),
                  ],
                )
                    :
                ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  controller: c.scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: chats.length + (c.isPaginationLoading.value ? 1 : 0),
                  separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xfff2f2f2)),
                  itemBuilder: (_, index) {
                    if (index == chats.length) {
                      return  Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator(
                          color: AppColor.primaryColor,
                          strokeWidth: 3,
                        )),
                      );
                    }
                    return _chatTile(c, chats[index]);
                  },
                ),
              );
            }),
          ),
          // Expanded(
          //   child: Obx(
          //     () {
          //       final chats = c.filteredChats;
          //       if (chats.isEmpty) {
          //         return Center(
          //           child: Text(
          //             'No chats found',
          //             style: GoogleFonts.poppins(
          //               fontSize: 12,
          //               color: const Color(0xff7E7E7E),
          //             ),
          //           ),
          //         );
          //       }
          //       return ListView.separated(
          //         padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          //         itemCount: chats.length,
          //         separatorBuilder: (_, __) => const Divider(
          //           height: 1,
          //           color: Color(0xfff2f2f2),
          //         ),
          //         itemBuilder: (_, index) => _chatTile(c, chats[index]),
          //       );
          //     },
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 12,
        16,
        16,
      ),
      color: AppColor.primaryColor,
      child: Text(
        'Message',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _searchField(TenantMessageListController c) {
    return Container(
      decoration: BoxDecoration(
        // color: const Color(0xffF3F3FF),
        color: const Color(0xfff5f5ff),
        borderRadius: BorderRadius.circular(7),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          SvgPicture.asset(
            ProjectImages.search,
            width: 18,
            height: 18,
            color: AppColor.blackColor,
            // colorFilter: const ColorFilter.mode(Color(0xff9CA3AF), BlendMode.srcIn),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: c.updateSearch,
              style:  GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xff12110D),
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                hintText: 'Search Chats',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xff12110D),
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChips(TenantMessageListController c) {
    return SizedBox(
      height: 36,
      child: Obx(() {

        final selectedIndex = c.selectedFilterIndex.value;

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: c.filterLabels.length,
          separatorBuilder: (_, __) =>
          const SizedBox(width: 8),

          itemBuilder: (_, index) {

            final selected = selectedIndex == index;

            return GestureDetector(
              onTap: () => c.selectFilter(index),

              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),

                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: selected
                      ? AppColor.primaryColor
                      : const Color(0xffF3F3FF),

                  borderRadius: BorderRadius.circular(5),
                ),

                child: Text(
                  c.filterLabels[index],
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? Colors.white
                        : AppColor.textColor,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
  // Widget _filterChips(TenantMessageListController c) {
  //   return SizedBox(
  //     height: 36,
  //     child: ListView.separated(
  //       scrollDirection: Axis.horizontal,
  //       padding: const EdgeInsets.symmetric(horizontal: 16),
  //       itemCount: c.filterLabels.length,
  //       separatorBuilder: (_, __) => const SizedBox(width: 8),
  //       itemBuilder: (_, index) {
  //         final selected = c.selectedFilterIndex.value == index;
  //         return GestureDetector(
  //           onTap: () => c.selectFilter(index),
  //           child: AnimatedContainer(
  //             duration: const Duration(milliseconds: 200),
  //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //             decoration: BoxDecoration(
  //               color: selected ? AppColor.primaryColor : const Color(0xffF6F7F8),
  //               borderRadius: BorderRadius.circular(20),
  //             ),
  //             child: Text(
  //               c.filterLabels[index],
  //               style: GoogleFonts.poppins(
  //                 fontSize: 11,
  //                 fontWeight: FontWeight.w500,
  //                 color: selected ? Colors.white : AppColor.textColor,
  //               ),
  //             ),
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }

  Widget _chatTile(TenantMessageListController c, TenantChatListItem item) {
    return InkWell(
      onTap: () => c.openChat(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Network avatar
            ClipOval(
              child: item.avatarUrl.isNotEmpty
                  ? Image.network(
                item.avatarUrl,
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
            //   radius: 26,
            //   backgroundImage: item.avatarUrl.isNotEmpty
            //       ? NetworkImage(item.avatarUrl)
            //       : AssetImage(ProjectImages.personImg) as ImageProvider,
            // ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: item.isUnread
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: AppColor.blackColor,
                                ),
                              ),
                            ),
                            if (item.purpose == 'sale') ...[
                              const SizedBox(width: 6),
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
                            ],
                          ],
                        ),
                      ),
                      Text(
                        item.timeLabel,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Color(0xff515151),
                            fontWeight: FontWeight.w400
                        ),
                        // style: GoogleFonts.poppins(
                        //   fontSize: 11,
                        //   color: item.isUnread
                        //       ? AppColor.primaryColor
                        //       : const Color(0xff515151),
                        //   fontWeight: FontWeight.w400,
                        // ),
                      ),
                    ],
                  ),
                  if (item.purpose == 'sale' &&
                      item.propertyTitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.salePrice != null && item.salePrice! > 0
                          ? '${item.propertyTitle} • ${ListingUtils.formatPriceNumber(item.salePrice!, currency: item.currency)}'
                          : item.propertyTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColor.primaryColor,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: item.isUnread
                                ? AppColor.blackColor
                                : const Color(0xff7E7E7E),
                            fontWeight: item.isUnread
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      // Unread badge
                      if (item.unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColor.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.unreadCount > 99
                                ? '99+'
                                : item.unreadCount.toString(),
                            style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  /*Widget _chatTile(TenantMessageListController c, TenantChatListItem item) {
    return InkWell(
      onTap: () => c.openChat(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: AssetImage(item.avatarAsset),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColor.blackColor,
                          ),
                        ),
                      ),
                      Text(
                        item.timeLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Color(0xff515151),
                          fontWeight: FontWeight.w400
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColor.blackColor,
                        fontWeight: FontWeight.w400
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }*/
}
