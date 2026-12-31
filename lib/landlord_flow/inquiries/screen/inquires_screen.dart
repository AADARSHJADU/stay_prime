import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/inquiries/controller/inquiries_controller.dart';
import 'package:stay_prime/landlord_flow/inquiries/model/get_landlord_enquiries_model.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../../utils/app_constant.dart';
import 'chat_screen.dart';

class InquiresScreen extends StatelessWidget {
  InquiresScreen({super.key, this.showBackButton = false});

  final bool showBackButton;
  final InquiriesController controller = Get.put(InquiriesController());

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
              child: Obx(() {
                if (controller.isSearchActive.value) {
                  return Row(
                    children: [
                      if (showBackButton)
                        InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: 10,
                              top: 4,
                              bottom: 4,
                            ),
                            child: SvgPicture.asset(
                              ProjectImages.arrowBack,
                              width: 16,
                              height: 16,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColor.whiteColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xffE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              SvgPicture.asset(ProjectImages.search,
                                  width: 16, height: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: controller.searchTextController,
                                  autofocus: true,
                                  onChanged: controller.onSearchChanged,
                                  style: GoogleFonts.poppins(
                                    color: AppColor.textColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    hintText: 'Search by name, property...',
                                    hintStyle: GoogleFonts.poppins(
                                      color: AppColor.greyColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                              Obx(() =>
                              controller.searchQuery.value.isNotEmpty
                                  ? GestureDetector(
                                onTap: controller.clearSearch,
                                child: const Icon(Icons.close,
                                    size: 16, color: Colors.grey),
                              )
                                  : const SizedBox.shrink()),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: controller.toggleSearch,
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            color: AppColor.primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // ── Default mode: title + search/filter icons ──
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showBackButton)
                      InkWell(
                        onTap: () => Get.back(),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: 12,
                            top: 4,
                            bottom: 4,
                          ),
                          child: SvgPicture.asset(
                            ProjectImages.arrowBack,
                            width: 16,
                            height: 16,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inquiries',
                            style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage all inquiries on your listings.',
                            style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: controller.toggleSearch,
                      child: SvgPicture.asset(ProjectImages.search,
                          width: 17, height: 17),
                    ),
                    // const SizedBox(width: 10),
                    // GestureDetector(
                    //   // onTap: controller.onFilter,
                    //   child: SvgPicture.asset(ProjectImages.filter,
                    //       width: 17, height: 17),
                    // ),
                  ],
                );
              }),
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(() => Row(
                children: [
                  for (final opt in const [
                    ('all', 'All'),
                    ('rent', 'For Rent'),
                    ('sale', 'For Sale'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => controller.selectPurposeFilter(opt.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: controller.selectedPurposeFilter.value ==
                                    opt.$1
                                ? AppColor.primaryColor
                                : AppColor.whiteColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: controller.selectedPurposeFilter.value ==
                                      opt.$1
                                  ? AppColor.primaryColor
                                  : const Color(0xffE5E7EB),
                            ),
                          ),
                          child: Text(
                            opt.$2,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: controller.selectedPurposeFilter.value ==
                                      opt.$1
                                  ? Colors.white
                                  : AppColor.textColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              )),
            ),
            const SizedBox(height: 8),
            // ── Tab Bar ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 40,
                child: Obx(() => Container(
                  decoration: BoxDecoration(
                    color: AppColor.whiteColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: InquiryTab.values.map((tab) {
                      final selected = controller.selectedTab.value == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => controller.selectTab(tab),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColor.primaryColor
                                  : AppColor.whiteColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${controller.tabLabel(tab)} (${controller.countFor(tab)})',
                              style: GoogleFonts.poppins(
                                color: selected
                                    ? Colors.white
                                    : AppColor.textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )),
              ),
            ),
            const SizedBox(height: 8),
            // ── List ──
            Expanded(
              child: Obx(() {
                // First load
                if (controller.isLoading.value) {
                  return  Center(child: CircularProgressIndicator(
                    color: AppColor.primaryColor,strokeWidth: 3,
                  ));
                }

                // filteredItems getter khud selectedTab.value aur
                // searchQuery.value dono read karta hai, is liye ye Obx
                // dono ke change hone par automatically rebuild hoga.
                final items = controller.filteredItems;

                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      controller.searchQuery.value.isNotEmpty
                          ? 'No inquiries match "${controller.searchTextController.text}"'
                          : 'No inquiries found',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 14,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  strokeWidth: 3,
                  color: AppColor.primaryColor,
                  onRefresh: () => controller.getEnquiries(isRefresh: true),
                  child: ListView.separated(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length + (controller.isLoadingMore.value ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      // Bottom loader
                      if (index == items.length) {
                        return  Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,),
                          ),
                        );
                      }
                      final item = items[index];
                      return _InquiryCard(
                        item: item,
                        onChat: () async {
                          print('item.tenant?.name===${item.tenant?.name}');
                          final locParts = [
                            item.listing?.city ?? '',
                            item.listing?.state ?? '',
                            item.listing?.country ?? '',
                          ].where((e) => e.trim().isNotEmpty).toList();
                          await Get.to(
                                () => const ChatScreen(),
                            arguments: {
                              // 'image': AppConstant.imageUrl + item.tenant!.profilePicUrl ?? '',
                              'image': item.tenant?.profilePicUrl != null
                                  ? AppConstant.imageUrl + item.tenant!.profilePicUrl!
                                  : '',
                              'name': item.tenant?.name ?? '',
                              'enquiryId': item.id ?? item.latestMessage?.enquiryId,
                              'userId': item.tenantId ?? item.tenant?.id ?? 0,
                              'listingId': item.listing?.listingId ?? item.listingId?.toString() ?? '',
                              'propertyTitle': item.listing?.title ?? '',
                              'address': locParts.join(', '),
                              'purpose': item.listing?.purpose ?? 'rent',
                              'salePrice': item.listing?.salePrice,
                              'currency': item.listing?.currency ?? 'USD',
                              'city': item.listing?.city ?? '',
                              'state': item.listing?.state ?? '',
                              'country': item.listing?.country ?? '',
                            },
                          );
                          controller.getEnquiries(isRefresh: true);
                        },
                        onCall: (){
                          controller.callNumber(item.tenant!.mobile??'');
                        },
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  const _InquiryCard({
    required this.item,
    required this.onChat,
    required this.onCall,
  });

  final Items item;
  final VoidCallback onChat;
  final VoidCallback onCall;

  Color _statusColor(String? status) {
    switch (status) {
      case 'open':     return const Color(0xff16A34A);
      case 'resolved': return const Color(0xff2563EB);
      case 'closed':   return const Color(0xffDC2626);
      default:         return AppColor.greyColor;
    }
  }

  Color _statusBgColor(String? status) {
    switch (status) {
      case 'open':     return const Color(0xffDCFCE7);
      case 'resolved': return const Color(0xffDBEAFE);
      case 'closed':   return const Color(0xffFEE2E2);
      default:         return const Color(0xffF3F4F6);
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'open':     return 'New';
      case 'resolved': return 'In Contact';
      case 'closed':   return 'Closed';
      default:         return status ?? '';
    }
  }

  String _timeAgo(String? createdAt) {
    if (createdAt == null) return '';
    final dt = DateTime.tryParse(createdAt);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final tenant = item.tenant;
    final listing = item.listing;
    final latestMsg = item.latestMessage;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColor.primaryColor.withOpacity(0.1),
                backgroundImage: tenant?.profilePicUrl != null
                    ? NetworkImage(
                    AppConstant.imageUrl + tenant!.profilePicUrl!)
                    : AssetImage(ProjectImages.landLordProfile) as ImageProvider,
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            tenant?.name ?? 'Unknown',
                            style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          _timeAgo(item.createdAt),
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            listing?.title ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (listing?.purpose == 'sale')
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColor.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              listing?.salePrice != null &&
                                      listing!.salePrice! > 0
                                  ? 'SALE • ${ListingUtils.formatPriceNumber(listing.salePrice!, currency: listing.currency ?? 'USD')}'
                                  : 'FOR SALE',
                              style: GoogleFonts.poppins(
                                color: AppColor.primaryColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    if (latestMsg?.content != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xffF5F6FA),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          latestMsg!.content!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          onTap: onChat,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColor.whiteColor,
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.greyColor.withOpacity(0.4),
                                  blurRadius: 7,
                                  offset: const Offset(5, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  ProjectImages.msgBottom,
                                  width: 16,
                                  height: 16,
                                  colorFilter: ColorFilter.mode(
                                    AppColor.primaryColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Chat',
                                  style: GoogleFonts.poppins(
                                    color: AppColor.primaryColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: onCall,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 13, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColor.primaryColor,
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.greyColor.withOpacity(0.4),
                                  blurRadius: 7,
                                  offset: const Offset(5, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  ProjectImages.call,
                                  width: 16,
                                  height: 16,
                                  colorFilter: const ColorFilter.mode(
                                    Colors.white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Call',
                                  style: GoogleFonts.poppins(
                                    color: AppColor.whiteColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}




///working code
/*class InquiresScreen extends StatelessWidget {
  InquiresScreen({super.key, this.showBackButton = false});

  final bool showBackButton;
  final InquiriesController controller = Get.put(InquiriesController());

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
                          'Inquiries',
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage all inquiries on your listings.',
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SvgPicture.asset(ProjectImages.search, width: 17, height: 17),
                  SizedBox(width: 10),
                  SvgPicture.asset(ProjectImages.filter, width: 17, height: 17),
                  // Icon(Icons.search, color: AppColor.textColor, size: 26),
                  // Icon(Icons.tune, color: AppColor.textColor, size: 24),
                ],
              ),
            ),
            SizedBox(height: 10),
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 16),
            //   child: SizedBox(
            //     height: 40,
            //     child: Obx(
            //       () => Container(
            //         decoration: BoxDecoration(
            //             color: AppColor.whiteColor,
            //             boxShadow: [
            //               BoxShadow(
            //                 color: Colors.black.withOpacity(0.06),
            //                 blurRadius: 10,
            //                 offset: const Offset(0, -2),
            //               ),
            //             ],
            //           ),
            //         child: ListView(
            //           scrollDirection: Axis.horizontal,
            //           padding: const EdgeInsets.symmetric(horizontal: 12),
            //           children: InquiryTab.values.map((tab) {
            //             final selected = controller.selectedTab.value == tab;
            //             final label = controller.tabLabel(tab);
            //             final count = controller.countFor(tab);
            //             return Padding(
            //               padding: const EdgeInsets.only(right: 8),
            //               child: GestureDetector(
            //                 onTap: () => controller.selectTab(tab),
            //                 child: AnimatedContainer(
            //                   duration: const Duration(milliseconds: 180),
            //                   padding: const EdgeInsets.symmetric(
            //                     horizontal: 14,
            //                     vertical: 10,
            //                   ),
            //                   decoration: BoxDecoration(
            //                     color: selected
            //                         ? AppColor.primaryColor
            //                         : AppColor.whiteColor,
            //                     borderRadius: BorderRadius.circular(4),
            //                     // border: Border.all(
            //                     //   color: selected ? AppColor.primaryColor : const Color(0xffE5E7EB),
            //                     // ),
            //                   ),
            //                   child: Text(
            //                     '$label ($count)',
            //                     style: GoogleFonts.poppins(
            //                       color: selected
            //                           ? Colors.white
            //                           : AppColor.textColor,
            //                       fontSize: 12,
            //                       fontWeight: FontWeight.w600,
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             );
            //           }).toList(),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            // ── Tab Bar ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 40,
                child: Obx(() => Container(
                  decoration: BoxDecoration(
                    color: AppColor.whiteColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: InquiryTab.values.map((tab) {
                      final selected = controller.selectedTab.value == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => controller.selectTab(tab),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColor.primaryColor
                                  : AppColor.whiteColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${controller.tabLabel(tab)} (${controller.countFor(tab)})',
                              style: GoogleFonts.poppins(
                                color: selected
                                    ? Colors.white
                                    : AppColor.textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )),
              ),
            ),
            const SizedBox(height: 8),
            // ── List ──
            Expanded(
              child: Obx(() {
                // First load
                if (controller.isLoading.value) {
                  return  Center(child: CircularProgressIndicator(
                    color: AppColor.primaryColor,strokeWidth: 3,
                  ));
                }

                final items = controller.filteredItems;

                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      'No inquiries found',
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 14,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  strokeWidth: 3,
                  color: AppColor.primaryColor,
                  onRefresh: () => controller.getEnquiries(isRefresh: true),
                  child: ListView.separated(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length + (controller.isLoadingMore.value ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      // Bottom loader
                      if (index == items.length) {
                        return  Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,),
                          ),
                        );
                      }
                      final item = items[index];
                      return _InquiryCard(
                        item: item,
                        onChat: () async {
                            await Get.to(
                                  () => const ChatScreen(),
                              arguments: {
                                    'image':AppConstant.imageUrl + item.tenant!.profilePicUrl.toString() ?? '',
                                'name': item.tenant?.name ?? '',
                                      // 'isOnline': true,
                                      'enquiryId': item.latestMessage?.enquiryId,
                              },
                            );
                            controller.getEnquiries(isRefresh: true);
                        },
                        // onChat: () {
                        //   Get.to(
                        //         () => const ChatScreen(),
                        //     arguments: {
                        //       'name': item.tenant?.name ?? '',
                        //       // 'isOnline': true,
                        //       'enquiryId': item.latestMessage?.enquiryId,
                        //     },
                        //   );
                        // },
                        onCall: (){
                          controller.callNumber(item.tenant!.mobile??'');
                        },
                        // onCall: () => controller.onCall(item),
                      );
                    },
                  ),
                );
              }),
            ),

            // Expanded(
            //   child: ListView.separated(
            //     padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            //     itemCount: controller.filteredItems.length,
            //     separatorBuilder: (_, __) => const SizedBox(height: 12),
            //     itemBuilder: (_, index) {
            //       final item = controller.filteredItems[index];
            //       return _InquiryCard(
            //         item: item,
            //         onChat: () {
            //           Get.to(
            //             () => const ChatScreen(),
            //             arguments: {'name': item.name, 'isOnline': true},
            //           );
            //         },
            //         onCall: () => controller.onCall(item),
            //       );
            //     },
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  const _InquiryCard({
    required this.item,
    required this.onChat,
    required this.onCall,
  });

  final Items item;
  final VoidCallback onChat;
  final VoidCallback onCall;

  // Status badge color
  Color _statusColor(String? status) {
    switch (status) {
      case 'open':     return const Color(0xff16A34A); // green
      case 'resolved': return const Color(0xff2563EB); // blue
      case 'closed':   return const Color(0xffDC2626); // red
      default:         return AppColor.greyColor;
    }
  }

  Color _statusBgColor(String? status) {
    switch (status) {
      case 'open':     return const Color(0xffDCFCE7);
      case 'resolved': return const Color(0xffDBEAFE);
      case 'closed':   return const Color(0xffFEE2E2);
      default:         return const Color(0xffF3F4F6);
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'open':     return 'New';
      case 'resolved': return 'In Contact';
      case 'closed':   return 'Closed';
      default:         return status ?? '';
    }
  }

  String _timeAgo(String? createdAt) {
    if (createdAt == null) return '';
    final dt = DateTime.tryParse(createdAt);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final tenant = item.tenant;
    final listing = item.listing;
    final latestMsg = item.latestMessage;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColor.primaryColor.withOpacity(0.1),
                backgroundImage: tenant?.profilePicUrl != null
                    ? NetworkImage(
                    AppConstant.imageUrl + tenant!.profilePicUrl!)
                    : AssetImage(ProjectImages.landLordProfile) as ImageProvider,
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Name + Time + Status badge
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            tenant?.name ?? 'Unknown',
                            style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          _timeAgo(item.createdAt),
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        // Status badge
                        // Container(
                        //   padding: const EdgeInsets.symmetric(
                        //       horizontal: 8, vertical: 3),
                        //   decoration: BoxDecoration(
                        //     color: _statusBgColor(item.status),
                        //     borderRadius: BorderRadius.circular(20),
                        //   ),
                        //   child: Text(
                        //     _statusLabel(item.status),
                        //     style: GoogleFonts.poppins(
                        //       color: _statusColor(item.status),
                        //       fontSize: 9,
                        //       fontWeight: FontWeight.w600,
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    // Property title
                    Text(
                      listing?.title ?? '',
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Time ago + unread dot
                    // Row(
                    //   children: [
                    //
                    //     if (latestMsg?.isRead == false) ...[
                    //       const SizedBox(width: 6),
                    //       Container(
                    //         width: 6,
                    //         height: 6,
                    //         decoration: BoxDecoration(
                    //           color: AppColor.primaryColor,
                    //           shape: BoxShape.circle,
                    //         ),
                    //       ),
                    //       const SizedBox(width: 4),
                    //       Text(
                    //         'Unread',
                    //         style: GoogleFonts.poppins(
                    //           color: AppColor.primaryColor,
                    //           fontSize: 10,
                    //           fontWeight: FontWeight.w500,
                    //         ),
                    //       ),
                    //     ],
                    //   ],
                    // ),

                    // Latest message snippet
                    if (latestMsg?.content != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xffF5F6FA),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          latestMsg!.content!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],

                    // const SizedBox(height: 10),
                    //
                    // // Email + Mobile
                    // Row(
                    //   children: [
                    //     if (tenant?.email != null)
                    //       Row(
                    //         children: [
                    //           Icon(Icons.email_outlined,
                    //               size: 10, color: AppColor.greyColor),
                    //           const SizedBox(width: 4),
                    //           Text(
                    //             tenant!.email!,
                    //             style: GoogleFonts.poppins(
                    //               color: const Color(0xff868686),
                    //               fontSize: 10,
                    //               fontWeight: FontWeight.w500,
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     if (tenant?.mobile != null) ...[
                    //       const SizedBox(width: 5),
                    //       Container(
                    //           width: 1, height: 14, color: AppColor.greyColor),
                    //       const SizedBox(width: 5),
                    //       Row(
                    //         children: [
                    //           Icon(Icons.phone_outlined,
                    //               size: 10, color: AppColor.greyColor),
                    //           const SizedBox(width: 4),
                    //           Text(
                    //             tenant!.mobile!,
                    //             style: GoogleFonts.poppins(
                    //               color: const Color(0xff868686),
                    //               fontSize: 10,
                    //               fontWeight: FontWeight.w500,
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     ],
                    //   ],
                    // ),

                    const SizedBox(height: 14),

                    // Chat + Call buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Chat
                        InkWell(
                          onTap: onChat,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColor.whiteColor,
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.greyColor.withOpacity(0.4),
                                  blurRadius: 7,
                                  offset: const Offset(5, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  ProjectImages.msgBottom,
                                  width: 16,
                                  height: 16,
                                  colorFilter: ColorFilter.mode(
                                    AppColor.primaryColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Chat',
                                  style: GoogleFonts.poppins(
                                    color: AppColor.primaryColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Call
                        InkWell(
                          onTap: onCall,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 13, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColor.primaryColor,
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.greyColor.withOpacity(0.4),
                                  blurRadius: 7,
                                  offset: const Offset(5, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  ProjectImages.call,
                                  width: 16,
                                  height: 16,
                                  colorFilter: const ColorFilter.mode(
                                    Colors.white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Call',
                                  style: GoogleFonts.poppins(
                                    color: AppColor.whiteColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}*/


// class _InquiryCard extends StatelessWidget {
//   const _InquiryCard({
//     required this.item,
//     required this.onChat,
//     required this.onCall,
//   });
//
//   final Items item;
//   final VoidCallback onChat;
//   final VoidCallback onCall;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: AppColor.whiteColor,
//         borderRadius: BorderRadius.circular(6),
//         // border: Border.all(color: const Color(0xffE5E7EB)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               CircleAvatar(
//                 radius: 22,
//                 backgroundColor: AppColor.primaryColor.withOpacity(0.1),
//                 backgroundImage: AssetImage(ProjectImages.landLordProfile),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             item.name,
//                             style: GoogleFonts.poppins(
//                               color: AppColor.textColor,
//                               fontSize: 11,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                         Text(
//                           item.timeAgo,
//                           style: GoogleFonts.poppins(
//                             color: AppColor.textColor,
//                             fontSize: 11,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       item.propertyTitle,
//                       style: GoogleFonts.poppins(
//                         color: AppColor.textColor,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: const Color(0xffF5F6FA),
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: Text(
//                         item.snippet,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: GoogleFonts.poppins(
//                           color: AppColor.textColor,
//                           fontSize: 12,
//                           fontWeight: FontWeight.w500,
//                           height: 1.35,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Row(
//                       children: [
//                         Row(
//                           children: [
//                             SvgPicture.asset(
//                               ProjectImages.itProfessional,
//                               width: 10,
//                               height: 10,
//                             ),
//                             // Icon(Icons.work_outline, size: 14, color: AppColor.greyColor),
//                             const SizedBox(width: 4),
//                             Text(
//                               item.profession,
//                               style: GoogleFonts.poppins(
//                                 color: const Color(0xff868686),
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(width: 5),
//                         _verticalDivider(),
//                         SizedBox(width: 5),
//                         Row(
//                           children: [
//                             SvgPicture.asset(
//                               ProjectImages.location,
//                               width: 10,
//                               height: 10,
//                             ),
//                             // Icon(Icons.location_on_outlined, size: 14, color: AppColor.greyColor),
//                             const SizedBox(width: 4),
//                             Text(
//                               item.location,
//                               style: GoogleFonts.poppins(
//                                 color: const Color(0xff868686),
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 14),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         InkWell(
//                           onTap: onChat,
//                           child: Container(
//                             padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
//                             decoration: BoxDecoration(
//                                 color: AppColor.whiteColor,
//                                 borderRadius: BorderRadius.circular(5),
//                                 boxShadow: [
//                                   BoxShadow(
//                                       color: AppColor.greyColor.withOpacity(0.4),
//                                       blurRadius: 7,
//                                       offset: Offset(5, 3)
//                                   )
//                                 ]
//                               // border: Border.all(color: AppColor.greyColor.withOpacity(0.4),width: 0)
//                             ),
//                             child: Row(
//                               children: [
//                                 SvgPicture.asset(
//                                   ProjectImages.msgBottom,
//                                   width: 16,
//                                   height: 16,
//                                   colorFilter: ColorFilter.mode(
//                                     AppColor.primaryColor,
//                                     BlendMode.srcIn,
//                                   ),
//                                 ),
//                                 SizedBox(width: 5,),
//                                 Text(
//                                   'Chat',
//                                   style: GoogleFonts.poppins(
//                                     color: AppColor.primaryColor,
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Container(
//                           // width: 65,height: 30,
//                           padding: EdgeInsets.symmetric(horizontal: 13,vertical: 10),
//                           decoration: BoxDecoration(
//                               color: AppColor.primaryColor,
//                               borderRadius: BorderRadius.circular(5),
//                               boxShadow: [
//                                 BoxShadow(
//                                     color: AppColor.greyColor.withOpacity(0.4),
//                                     blurRadius: 7,
//                                     offset: Offset(5, 3)
//                                 )
//                               ]
//                             // border: Border.all(color: AppColor.greyColor.withOpacity(0.4),width: 0)
//                           ),
//                           child: Row(
//                             children: [
//                               SvgPicture.asset(
//                                 ProjectImages.call,
//                                 width: 16,
//                                 height: 16,
//                                 colorFilter: ColorFilter.mode(
//                                   AppColor.whiteColor,
//                                   BlendMode.srcIn,
//                                 ),
//                               ),
//                               SizedBox(width: 5,),
//                               Text(
//                                 'Call',
//                                 style: GoogleFonts.poppins(
//                                   color: AppColor.whiteColor,
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         // Expanded(
//                         //   child: ElevatedButton.icon(
//                         //     onPressed: onCall,
//                         //     icon: const Icon(
//                         //       Icons.phone_outlined,
//                         //       color: Colors.white,
//                         //       size: 18,
//                         //     ),
//                         //     label: Text(
//                         //       'Call',
//                         //       style: GoogleFonts.poppins(
//                         //         color: Colors.white,
//                         //         fontSize: 13,
//                         //         fontWeight: FontWeight.w600,
//                         //       ),
//                         //     ),
//                         //     style: ElevatedButton.styleFrom(
//                         //       backgroundColor: AppColor.primaryColor,
//                         //       padding: const EdgeInsets.symmetric(vertical: 10),
//                         //       elevation: 0,
//                         //       shape: RoundedRectangleBorder(
//                         //         borderRadius: BorderRadius.circular(8),
//                         //       ),
//                         //     ),
//                         //   ),
//                         // ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           // Container(
//           //   width: double.infinity,
//           //   padding: const EdgeInsets.all(10),
//           //   decoration: BoxDecoration(
//           //     color: const Color(0xffF5F6FA),
//           //     borderRadius: BorderRadius.circular(4),
//           //   ),
//           //   child: Text(
//           //     item.snippet,
//           //     maxLines: 2,
//           //     overflow: TextOverflow.ellipsis,
//           //     style: GoogleFonts.poppins(
//           //       color: AppColor.textColor,
//           //       fontSize: 12,
//           //       fontWeight: FontWeight.w500,
//           //       height: 1.35,
//           //     ),
//           //   ),
//           // ),
//           // const SizedBox(height: 10),
//           // Row(
//           //   children: [
//           //     Row(
//           //       children: [
//           //         SvgPicture.asset(
//           //           ProjectImages.itProfessional,
//           //           width: 10,
//           //           height: 10,
//           //         ),
//           //         // Icon(Icons.work_outline, size: 14, color: AppColor.greyColor),
//           //         const SizedBox(width: 4),
//           //         Text(
//           //           item.profession,
//           //           style: GoogleFonts.poppins(
//           //             color: const Color(0xff6B7280),
//           //             fontSize: 11,
//           //             fontWeight: FontWeight.w500,
//           //           ),
//           //         ),
//           //       ],
//           //     ),
//           //     SizedBox(width: 5),
//           //     _verticalDivider(),
//           //     SizedBox(width: 5),
//           //     Row(
//           //       children: [
//           //         SvgPicture.asset(
//           //           ProjectImages.location,
//           //           width: 10,
//           //           height: 10,
//           //         ),
//           //         // Icon(Icons.location_on_outlined, size: 14, color: AppColor.greyColor),
//           //         const SizedBox(width: 4),
//           //         Text(
//           //           item.location,
//           //           style: GoogleFonts.poppins(
//           //             color: const Color(0xff6B7280),
//           //             fontSize: 11,
//           //             fontWeight: FontWeight.w500,
//           //           ),
//           //         ),
//           //       ],
//           //     ),
//           //   ],
//           // ),
//           //
//           // const SizedBox(height: 14),
//           // Row(
//           //   mainAxisAlignment: MainAxisAlignment.end,
//           //   children: [
//           //     Container(
//           //       padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
//           //       decoration: BoxDecoration(
//           //         color: AppColor.whiteColor,
//           //         borderRadius: BorderRadius.circular(5),
//           //         boxShadow: [
//           //           BoxShadow(
//           //             color: AppColor.greyColor.withOpacity(0.4),
//           //             blurRadius: 7,
//           //             offset: Offset(5, 3)
//           //           )
//           //         ]
//           //         // border: Border.all(color: AppColor.greyColor.withOpacity(0.4),width: 0)
//           //       ),
//           //       child: Row(
//           //         children: [
//           //           SvgPicture.asset(
//           //             ProjectImages.msgBottom,
//           //             width: 16,
//           //             height: 16,
//           //             colorFilter: ColorFilter.mode(
//           //               AppColor.primaryColor,
//           //               BlendMode.srcIn,
//           //             ),
//           //           ),
//           //           SizedBox(width: 5,),
//           //           Text(
//           //             'Chat',
//           //             style: GoogleFonts.poppins(
//           //               color: AppColor.primaryColor,
//           //               fontSize: 13,
//           //               fontWeight: FontWeight.w600,
//           //             ),
//           //           ),
//           //         ],
//           //       ),
//           //     ),
//           //     const SizedBox(width: 10),
//           //     Container(
//           //       // width: 65,height: 30,
//           //       padding: EdgeInsets.symmetric(horizontal: 13,vertical: 10),
//           //       decoration: BoxDecoration(
//           //           color: AppColor.primaryColor,
//           //           borderRadius: BorderRadius.circular(5),
//           //           boxShadow: [
//           //             BoxShadow(
//           //                 color: AppColor.greyColor.withOpacity(0.4),
//           //                 blurRadius: 7,
//           //                 offset: Offset(5, 3)
//           //             )
//           //           ]
//           //         // border: Border.all(color: AppColor.greyColor.withOpacity(0.4),width: 0)
//           //       ),
//           //       child: Row(
//           //         children: [
//           //           SvgPicture.asset(
//           //             ProjectImages.call,
//           //             width: 16,
//           //             height: 16,
//           //             colorFilter: ColorFilter.mode(
//           //               AppColor.whiteColor,
//           //               BlendMode.srcIn,
//           //             ),
//           //           ),
//           //           SizedBox(width: 5,),
//           //           Text(
//           //             'Call',
//           //             style: GoogleFonts.poppins(
//           //               color: AppColor.whiteColor,
//           //               fontSize: 13,
//           //               fontWeight: FontWeight.w600,
//           //             ),
//           //           ),
//           //         ],
//           //       ),
//           //     ),
//           //     // Expanded(
//           //     //   child: ElevatedButton.icon(
//           //     //     onPressed: onCall,
//           //     //     icon: const Icon(
//           //     //       Icons.phone_outlined,
//           //     //       color: Colors.white,
//           //     //       size: 18,
//           //     //     ),
//           //     //     label: Text(
//           //     //       'Call',
//           //     //       style: GoogleFonts.poppins(
//           //     //         color: Colors.white,
//           //     //         fontSize: 13,
//           //     //         fontWeight: FontWeight.w600,
//           //     //       ),
//           //     //     ),
//           //     //     style: ElevatedButton.styleFrom(
//           //     //       backgroundColor: AppColor.primaryColor,
//           //     //       padding: const EdgeInsets.symmetric(vertical: 10),
//           //     //       elevation: 0,
//           //     //       shape: RoundedRectangleBorder(
//           //     //         borderRadius: BorderRadius.circular(8),
//           //     //       ),
//           //     //     ),
//           //     //   ),
//           //     // ),
//           //   ],
//           // ),
//         ],
//       ),
//     );
//   }
//
//   Widget _verticalDivider() {
//     return Container(width: 1, height: 18, color: AppColor.greyColor);
//   }
// }
