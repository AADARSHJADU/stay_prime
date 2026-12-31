import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/listing/controller/listing_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../../tenant_flow/saved_booking/screen/save_booking_list.dart';
import '../model/get_listing_model.dart';

class ListingScreen extends StatefulWidget {
  ListingScreen({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  State<ListingScreen> createState() => _ListingScreenState();
}

class _ListingScreenState extends State<ListingScreen> {
  final ListingController controller = Get.put(ListingController());
  final ScrollController _scrollController = ScrollController();


  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // List ke end ke 200px pehle load start karo
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      controller.fetchListings(loadMore: true);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColor.primaryColor,
        onPressed: controller.onAddNew,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (widget.showBackButton)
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
                              'Listings',
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Manage all your property listings',
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: controller.onAddNew,
                        borderRadius: BorderRadius.circular(5),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Add New',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                 /* Obx(() => Row(
                        children: [
                          for (final opt in const [
                            ('all', 'All'),
                            ('rent', 'For Rent'),
                            ('sale', 'For Sale'),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () =>
                                    controller.selectPurposeFilter(opt.$1),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: controller
                                                .selectedPurposeFilter.value ==
                                            opt.$1
                                        ? AppColor.primaryColor
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: controller.selectedPurposeFilter
                                                  .value ==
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
                                      color: controller.selectedPurposeFilter
                                                  .value ==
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
                  const SizedBox(height: 10),*/
                  Obx(() {
                    final selectedStatus = controller.selectedStatus.value;

                    return SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: ListingStatus.values.length,
                        separatorBuilder: (_, __) =>
                        const SizedBox(width: 8,),

                        itemBuilder: (_, index) {
                          final status = ListingStatus.values[index];

                          return _statusChip(
                            label: controller.statusLabel(status),
                            selected: selectedStatus == status,
                            dotColor: controller.statusColor(status),
                            onTap: () {
                              controller.changeStatus(status);
                            },
                          );
                        },
                      ),
                    );
                  }),
                  // SizedBox(
                  //   height: 36,
                  //   child: Obx(
                  //     () => ListView.separated(
                  //       scrollDirection: Axis.horizontal,
                  //       itemBuilder: (_, index) {
                  //         final status = ListingStatus.values[index];
                  //         final selected = controller.selectedStatus.value == status;
                  //         return _statusChip(
                  //           label: controller.statusLabel(status),
                  //           selected: selected,
                  //           dotColor: controller.statusColor(status),
                  //           onTap: () => controller.changeStatus(status),
                  //         );
                  //       },
                  //       separatorBuilder: (_, __) => const SizedBox(width: 8),
                  //       itemCount: ListingStatus.values.length,
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: 15),
                  Obx(() => Row(
                        children: [
                          for (final opt in const [
                            ('all', 'All'),
                            ('rent', 'For Rent'),
                            ('sale', 'For Sale'),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () =>
                                    controller.selectPurposeFilter(opt.$1),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: controller
                                                .selectedPurposeFilter.value ==
                                            opt.$1
                                        ? AppColor.primaryColor
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: controller.selectedPurposeFilter
                                                  .value ==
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
                                      color: controller.selectedPurposeFilter
                                                  .value ==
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
                  const SizedBox(height: 10),
                  Obx(() {
                    // final total = controller.filteredListings.length;
                    final total = controller.getListingList.length;

                    return Row(
                      children: [
                        Text(
                          'Total $total Listings',
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Sort by:',
                          style: GoogleFonts.poppins(
                            color: AppColor.primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: controller.toggleSort,
                          child: Text(
                            controller.selectedSort.value,
                            style: GoogleFonts.poppins(
                              color: AppColor.primaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColor.primaryColor,
                          size: 20,
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return  Center(child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ));
                }
                if (controller.getListingList.isEmpty) {
                  return Center(
                    child: Text(
                      'No listings found',
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 14,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                  // itemCount: controller.getListingList.length,
                  itemCount: controller.getListingList.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    if (index == controller.getListingList.length) {
                      return Obx(() => controller.isLoadingMore.value
                          ?  Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,)),
                      )
                          : const SizedBox.shrink(),
                      );
                    }

                    final item = controller.getListingList[index];
                    return
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _listingCard(_mapToListingItem(item),item.listingId,item),
                      );
                      /*_listingCard(_mapToListingItem(item))*/;  //  convert karke pass karo
                  },
                );
              }),
            ),
            // Expanded(
            //   child: Obx(() {
            //     final list = controller.filteredListings;
            //     return ListView.separated(
            //       padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
            //       itemBuilder: (_, index) => _listingCard(list[index]),
            //       separatorBuilder: (_, __) => const SizedBox(height: 12),
            //       itemCount: list.length,
            //     );
            //   }),
            // ),
          ],
        ),
      ),
    );
  }

  ListingItem _mapToListingItem(Items item) {
    ListingStatus status;
    if (item.isArchived == true) {
      status = ListingStatus.archived;
    } else {
      switch (item.status) {
        case 'approved':  status = ListingStatus.active; break;
        case 'pending':   status = ListingStatus.underReview; break;
        case 'rejected':  status = ListingStatus.reject; break;
        default:          status = ListingStatus.all;
      }
    }

    // Main image nikaalo
    // final mainImage = item.images?.firstWhere(
    //       (img) => img.isMain == true,
    //   orElse: () => item.images?.first ?? Images(),
    // );
    final images = item.images ?? [];
    final mainImage = images.isNotEmpty
        ? images.firstWhere(
          (img) => img.isMain == true,
      orElse: () => images.first,   // safe hai kyunki isNotEmpty check ho gaya
    )
        : null;

    return ListingItem(
      id: item.id?.toString() ?? '',
      title: item.title ?? 'No Title',
      location: [item.address1, item.city, item.state]
          .where((e) => e != null && e.isNotEmpty)
          .join(', '),
      price: item.rentPrice != null
          ? 'XAF ${item.rentPrice}/${item.rentPriceUnit ?? 'Month'}'
          : 'N/A',
      beds: item.roomDetails ?? '1',
      baths: item.bathrooms?.toString() ?? '1',
      furnished: item.furnishingStatus ?? 'Furnished',
      status: status,
      imageUrl: mainImage?.imageUrl,   //  network image ke liye
    );
  }

  Widget _statusChip({
    required String label,
    required bool selected,
    required Color dotColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColor.primaryColor
                : Colors.white,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.08),
            //     blurRadius: 10,
            //     offset: const Offset(0, 2),
            //   ),
            // ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [

              if (!selected && label != 'All') ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 8),
              ],

              Text(
                label,
                style: GoogleFonts.poppins(
                  color: selected
                      ? Colors.white
                      : const Color(0xff1F2937),

                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _statusChip({
  Widget _listingCard(ListingItem item, String? listingId, Items itemNew) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(6),
        // border: Border.all(color: const Color(0xffE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: AppColor.textColor.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(5, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          /// ACTIVE CARD
          if (item.status == ListingStatus.active) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _listingImage(item,listingId,itemNew),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _listingContent(item,itemNew),

                      const SizedBox(height: 5),

                      Divider(color: AppColor.greyColor, thickness: 1),

                      _actionRow(item,listingId, itemNew),
                    ],
                  ),
                ),
              ],
            ),
            // Row(
            //   crossAxisAlignment: CrossAxisAlignment.start,
            //   children: [
            //     _listingImage(item),
            //     const SizedBox(width: 10),
            //
            //     Expanded(child: _listingContent(item)),
            //   ],
            // ),
            //
            // const SizedBox(height: 8),
            //
            // Divider(color: AppColor.greyColor, thickness: 1,),
            //
            // _actionRow(item,listingId),
          ]
          /// UNDER REVIEW / DRAFT / ARCHIVED
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _listingImage(item,listingId,itemNew),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _listingContent(item,itemNew),

                      const SizedBox(height: 5),

                      Divider(color: AppColor.greyColor, thickness: 1),

                      _actionRow(item,listingId, itemNew),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      // child: Column(
      //   children: [
      //     Row(
      //       crossAxisAlignment: CrossAxisAlignment.start,
      //       children: [
      //         ClipRRect(
      //           borderRadius: BorderRadius.circular(8),
      //           child: Stack(
      //             children: [
      //
      //               Image.asset(
      //                 ProjectImages.listing_img1,
      //                 width: _imageWidth(item.status),
      //                 height: _imageHeight(item.status),
      //                 fit: BoxFit.cover,
      //                 // width: 110,
      //                 // height:  item.status == 'Under Review' ?100:77,
      //                 // fit: BoxFit.fill,
      //               ),
      //               Positioned(
      //                 top: 4,
      //                 left: 4,
      //                 child: Container(
      //                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      //                   decoration: BoxDecoration(
      //                     color: _statusColor(item.status).withOpacity(0.95),
      //                     borderRadius: BorderRadius.circular(12),
      //                   ),
      //                   child: Row(
      //                     children: [
      //                       Icon(Icons.circle,size: 5,color: _statusTextColor(item.status),),
      //                       SizedBox(width: 5,),
      //                       Text(
      //                         _statusText(item.status),
      //                         style: GoogleFonts.poppins(
      //                           color: _statusTextColor(item.status),
      //                           fontSize: 9,
      //                           fontWeight: FontWeight.w600,
      //                         ),
      //                       ),
      //                     ],
      //                   ),
      //                 ),
      //               ),
      //             ],
      //           ),
      //         ),
      //         const SizedBox(width: 10),
      //         Expanded(
      //           child: Column(
      //             crossAxisAlignment: CrossAxisAlignment.start,
      //             children: [
      //               Text(
      //                 item.title,
      //                 // maxLines: 2,
      //                 overflow: TextOverflow.ellipsis,
      //                 style: GoogleFonts.poppins(
      //                   color: AppColor.textColor,
      //                   fontSize: 12,
      //                   fontWeight: FontWeight.w600,
      //                   // height: 1.2,
      //                 ),
      //               ),
      //               const SizedBox(height: 8),
      //               Row(
      //                 children: [
      //                    Icon(Icons.location_on_outlined, size: 14, color: AppColor.textColor),
      //                   const SizedBox(width: 2),
      //                   Expanded(
      //                     child: Text(
      //                       item.location,
      //                       maxLines: 1,
      //                       overflow: TextOverflow.ellipsis,
      //                       style: GoogleFonts.poppins(
      //                         color:  AppColor.textColor,
      //                         fontSize: 9,
      //                         fontWeight: FontWeight.w500,
      //                       ),
      //                     ),
      //                   ),
      //                 ],
      //               ),
      //               const SizedBox(height: 5),
      //               Text(
      //                 item.price,
      //                 style: GoogleFonts.poppins(
      //                   color: AppColor.primaryColor,
      //                   fontSize: 12,
      //                   fontWeight: FontWeight.w500,
      //                 ),
      //               ),
      //               const SizedBox(height: 8),
      //               Row(
      //                 children: [
      //                   _metaText('${item.beds} BHK',ProjectImages.bhkIcon),
      //                   SizedBox(width: 5,),
      //                   // _dot(),
      //                   // VerticalDivider(color: Color(0xff8C8C8C),width: 1,thickness: 5,),
      //                   _metaText('${item.baths} Bath',ProjectImages.bath),
      //                   SizedBox(width: 5,),
      //                   _metaText(item.furnished,ProjectImages.furnished),
      //                 ],
      //               ),
      //             ],
      //           ),
      //         ),
      //       ],
      //     ),
      //     const SizedBox(height: 8),
      //     Divider(color: AppColor.greyColor,thickness: 1,),
      //     _actionRow(item),
      //   ],
      // ),
    );
  }

  Widget _listingImage(ListingItem item, String? listingId, Items itemNew) {

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          //  API image ya fallback asset
          item.imageUrl != null && item.imageUrl!.isNotEmpty
              ? Image.network(
           AppConstant.imageUrl +  item.imageUrl!,
            width: _imageWidth(item.status),
            height: _imageHeight(item.status),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Image.asset(
              ProjectImages.listing_img1,
              width: _imageWidth(item.status),
              height: _imageHeight(item.status),
              fit: BoxFit.cover,
            ),
          )
              : Image.asset(
            ProjectImages.listing_img1,
            width: _imageWidth(item.status),
            height: _imageHeight(item.status),
            fit: BoxFit.cover,
          ),

          Positioned(
            top: 4, left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _statusColor(item.status).withOpacity(0.95),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.circle, size: 5, color: _statusTextColor(item.status)),
                  const SizedBox(width: 5),
                  Text(
                    _statusText(item.status),
                    style: GoogleFonts.poppins(
                      color: _statusTextColor(item.status),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          item.status == ListingStatus.archived?
              SizedBox():
          Positioned(
            bottom: 6,
            right: 6,
            child: InkWell(
              onTap: () {
                print(listingId);
                controller.listingArchive(listingId!,true);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primaryColor.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.archive_outlined,
                      size: 12,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Archive',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _listingImage(ListingItem item) {
  Widget _listingContent(ListingItem item, Items itemNew) {
    final isSale = itemNew.purpose == 'sale';
    final isBoosted = ListingUtils.isListingBoostActive(
      isActivelyBoosted: itemNew.isActivelyBoosted,
      isBoosted: itemNew.isBoosted,
      boostExpiresAt: itemNew.boostExpiresAt,
    );
    final boostDays = ListingUtils.boostDaysRemaining(itemNew.boostExpiresAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSale || isBoosted) ...[
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (isSale)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    ListingUtils.formatSaleStatus(itemNew.saleStatus)
                        .toUpperCase(),
                    style: GoogleFonts.poppins(
                      color: AppColor.primaryColor,
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (isBoosted)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xffFEF3C7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    boostDays > 0 ? 'BOOSTED • ${boostDays}d left' : 'BOOSTED',
                    style: GoogleFonts.poppins(
                      color: const Color(0xffB45309),
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        Text(
          item.title,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 6),

        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 14,
              color: AppColor.textColor,
            ),

            const SizedBox(width: 2),

            Expanded(
              child: Text(
                item.location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        Text(
          isSale
              ? ListingUtils.formatPriceNumber(
                  itemNew.salePrice ?? 0,
                  currency: itemNew.currency ?? 'USD',
                )
              : 'XAF ${(double.tryParse(itemNew.rentPrice?.toString() ?? '')?.toInt().toString()) ?? itemNew.rentPrice ?? 'N/A'} /${formatRentUnit(itemNew.rentPriceUnit)}',
          style: GoogleFonts.poppins(
            color: AppColor.primaryColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),

        if (item.status == ListingStatus.reject &&
            (itemNew.rejectionReason ?? '').isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'Reason: ${itemNew.rejectionReason}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: const Color(0xffDC2626),
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],

        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _metaText(
                  isSale
                      ? '${itemNew.bedrooms ?? 0} Beds'
                      : '${item.beds}',
                  ProjectImages.bhkIcon),
            ),
            Expanded(
              child: _metaText('${item.baths} Bath', ProjectImages.bath),
            ),
            Expanded(
              child: _metaText(
                  isSale
                      ? (itemNew.propertyArea != null
                          ? '${itemNew.propertyArea} ${itemNew.propertyUnit ?? ''}'
                          : (itemNew.landUseType ?? 'Sale'))
                      : (item.furnished ?? ''),
                  ProjectImages.furnished),
            ),
          ],
        )
        // Row(
        //   children: [
        //     _metaText('${item.beds} ', ProjectImages.bhkIcon),
        //     // _metaText('${item.beds} BHK', ProjectImages.bhkIcon),
        //
        //     const SizedBox(width: 5),
        //
        //     _metaText('${item.baths} Bath', ProjectImages.bath),
        //
        //     const SizedBox(width: 5),
        //
        //     _metaText(item.furnished, ProjectImages.furnished),
        //   ],
        // ),
      ],
    );
  }

  double _imageHeight(ListingStatus status) {
    switch (status) {
      case ListingStatus.active:
        return 130;

      case ListingStatus.boosted:
        return 130;

      case ListingStatus.underReview:
        return 130;

      case ListingStatus.reject:
        return 130;

      case ListingStatus.archived:
        return 130;

      case ListingStatus.all:
        return 77;
    }
  }

  double _imageWidth(ListingStatus status) {
    switch (status) {
      case ListingStatus.active:
        return 130;

      case ListingStatus.boosted:
        return 130;

      case ListingStatus.underReview:
        return 130;

      case ListingStatus.reject:
        return 130;

      case ListingStatus.archived:
        return 130;

      case ListingStatus.all:
        return 110;
    }
  }

  Widget _actionRow(ListingItem item, String? listingId, Items itemNew) {
    if (item.status == ListingStatus.reject) {
      return SizedBox(
        // width: double.infinity,
        // child: InkWell(
        //   onTap: () {
        //     controller.onContinueEditing(item.id);
        //   },
        //   child: Row(
        //     mainAxisAlignment: MainAxisAlignment.center,
        //     children: [
        //       /// IMAGE ICON
        //       SvgPicture.asset(
        //         ProjectImages.edit,
        //         width: 10,
        //         height: 10,
        //         fit: BoxFit.contain,
        //       ),
        //
        //       const SizedBox(width: 6),
        //
        //       Text(
        //         'Continue Editing',
        //         style: GoogleFonts.poppins(
        //           fontSize: 12,
        //           fontWeight: FontWeight.w500,
        //           color: AppColor.textColor,
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
      );
    }

    if (item.status == ListingStatus.archived) {
      return SizedBox(
        width: double.infinity,
        child: InkWell(
          onTap: () {
            print(listingId);
            controller.listingArchive(listingId!,false);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// IMAGE ICON
              SvgPicture.asset(
                ProjectImages.restore,
                width: 11,
                height: 11,
                fit: BoxFit.contain,
              ),

              const SizedBox(width: 6),

              Text(
                'Restore',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textColor,
                ),
              ),
            ],
          ),
        ),
        /*OutlinedButton.icon(
          onPressed: () => controller.onRestore(item.id),
          icon: const Icon(Icons.restore, size: 16),
          label: Text(
            'Restore',
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColor.primaryColor,
            side: const BorderSide(color: Color(0xffDBEAFE)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
        ),*/
      );
    }

    if (item.status == ListingStatus.active) {
      final canBoost = ListingUtils.canBoostListing(
        status: itemNew.status,
        isArchived: itemNew.isArchived,
        purpose: itemNew.purpose,
        isBooked: itemNew.isBooked,
        saleStatus: itemNew.saleStatus,
        isActivelyBoosted: itemNew.isActivelyBoosted,
        isBoosted: itemNew.isBoosted,
        boostExpiresAt: itemNew.boostExpiresAt,
      );
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _actionBtn(
                  'View',
                  ProjectImages.view,
                  () => controller.onView(listingId!),
                ),
              ),
              if (canBoost) ...[
                _verticalDivider(),
                Expanded(
                  child: InkWell(
                    onTap: () => controller.openBoostProperty(listingId!),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bolt,
                              size: 14, color: AppColor.primaryColor),
                          const SizedBox(width: 2),
                          Text(
                            'Boost',
                            style: GoogleFonts.poppins(
                              color: AppColor.primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
             /* _verticalDivider(),
              _actionBtn(
                'Inquires',
                ProjectImages.inquires,
                () => controller.onMore(listingId!),
              ),*/
            ],
          ),
          if (itemNew.purpose == 'sale') ...[
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: PopupMenuButton<String>(
                onSelected: (status) => controller.updateSaleStatus(
                  listingId: listingId!,
                  saleStatus: status,
                ),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'for_sale', child: Text('For Sale')),
                  PopupMenuItem(
                      value: 'under_offer', child: Text('Under Offer')),
                  PopupMenuItem(value: 'sold', child: Text('Sold')),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sell_outlined,
                          size: 13, color: AppColor.primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        'Status: ${ListingUtils.formatSaleStatus(itemNew.saleStatus)} ▾',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }
    if (item.status == ListingStatus.underReview) {
      return Row(
        children: [
          Expanded(
            child: _actionBtn(
              'View',
              ProjectImages.view,
              () => controller.onView(listingId!),
            ),
          ),
          _verticalDivider(),
          Expanded(
            child: _actionBtn(
              'Edit',
              ProjectImages.edit,
              () => controller.onEdit(listingId!),
            ),
          ),
          // const SizedBox(width: 8),
          // Expanded(child: _actionBtn('Inquires', ProjectImages.inquires, () => controller.onMore(item.id))),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: _actionBtn(
            'View',
            ProjectImages.view,
            () => controller.onView(listingId!),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _actionBtn(
            'Edit',
            ProjectImages.edit,
            () => controller.onEdit(listingId!),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _actionBtn(
            'Inquires',
            ProjectImages.inquires,
            () => controller.onMore(listingId!),
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 18,
      color: AppColor.greyColor.withOpacity(0.5),
    );
  }

  Widget _actionBtn(String label, String icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          // border: Border.all(color: const Color(0xffE5E7EB)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              width: 12,
              height: 12,
              color: AppColor.primaryColor,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _metaText(String text, String icon) {
    return Row(
      children: [
        SvgPicture.asset(icon, width: 12, height: 12),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: const Color(0xff6B7280),
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
  // Widget _metaText(String text, String icon) {
  //   return Row(
  //     children: [
  //       SvgPicture.asset(icon, width: 12, height: 12),
  //       SizedBox(width: 4),
  //       Text(
  //         text,
  //         overflow: TextOverflow.ellipsis,
  //         style: GoogleFonts.poppins(
  //           color: const Color(0xff6B7280),
  //           fontSize: 8,
  //           fontWeight: FontWeight.w500,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _dot() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        color: Color(0xff9CA3AF),
        shape: BoxShape.circle,
      ),
    );
  }

  String _statusText(ListingStatus status) {
    switch (status) {
      case ListingStatus.active:
        return 'Active';
      case ListingStatus.boosted:
        return 'Boosted';
      case ListingStatus.underReview:
        return 'Under Review';
      case ListingStatus.reject:
        return 'Reject';
      case ListingStatus.archived:
        return 'Archived';
      case ListingStatus.all:
        return 'All';
    }
  }

  Color _statusTextColor(ListingStatus status) {
    switch (status) {
      case ListingStatus.active:
        return AppColor.primaryColor;
      case ListingStatus.boosted:
        return AppColor.primaryColor;
      case ListingStatus.underReview:
        return Color(0xffF99F18);
      case ListingStatus.reject:
        return Color(0xff8C8C8C);
      case ListingStatus.archived:
        return Color(0xff8C8C8C);
      case ListingStatus.all:
        return AppColor.primaryColor;
    }
  }

  Color _statusColor(ListingStatus status) {
    switch (status) {
      case ListingStatus.active:
        return const Color(0xffEDF6FC);
      case ListingStatus.boosted:
        return const Color(0xffEDF6FC);
      case ListingStatus.underReview:
        return const Color(0xffEDF6FC);
      case ListingStatus.reject:
        return const Color(0xffEDF6FC);
      case ListingStatus.archived:
        return const Color(0xffEDF6FC);
      case ListingStatus.all:
        return AppColor.primaryColor;
    }
  }
}
