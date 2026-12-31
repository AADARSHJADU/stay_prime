import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/saved_booking/controller/save_booking_list_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../property/screen/tenant_property_detail_screen.dart';
import '../model/get_tenant_wishlist_model.dart';

class SaveBookingList extends StatelessWidget {
  SaveBookingList({super.key});

  final SaveBookingListController controller =
      Get.isRegistered<SaveBookingListController>()
      ? Get.find<SaveBookingListController>()
      : Get.put(SaveBookingListController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    final c = controller;

    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value && c.wishlistItemsApi.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ),
                );
              }
              return RefreshIndicator(
                strokeWidth: 2,
                color: AppColor.primaryColor,
                onRefresh: () => c.getWishListApi(),
                child: c.wishlistItemsApi.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: Center(
                              child: Text(
                                'No saved properties yet',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xff7E7E7E),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        controller: c.scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        // itemCount: c.wishlistItems.length,
                        itemCount:
                            c.wishlistItemsApi.length +
                            (c.isLoadingMore.value ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (_, index) {
                          if (index == c.wishlistItemsApi.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          return _wishlistCard(c, c.wishlistItemsApi[index]);
                        },
                      ),
              );
            }),
          ),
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
        'Wishlist',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _wishlistCard(SaveBookingListController c, GetTenantWishlist item) {
    // Get main image or first image
    String? imageUrl;

    if (item.images != null && item.images!.isNotEmpty) {
      final mainImage = item.images!.where((e) => e.isMain == true).toList();

      imageUrl = mainImage.isNotEmpty
          ? mainImage.first.imageUrl
          : item.images!.first.imageUrl;
    }

    return GestureDetector(
      onTap: () {
        // Navigate to detail screen with listingId
      },
      child: Container(
        decoration: const BoxDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE STACK
            Stack(
              children: [
                InkWell(
                  onTap: () {
                    c.onPropertyTapNew(item.listingId.toString());
                    // Get.to(
                    //       () => TenantPropertyDetailScreen(),
                    //   arguments: {'listingId': item.listingId},
                    // );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? Image.network(
                            AppConstant.imageUrl + imageUrl,
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: double.infinity,
                              height: 160,
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                              ),
                            ),
                            loadingBuilder: (_, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: double.infinity,
                                height: 160,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            },
                          )
                        : Container(
                            width: double.infinity,
                            height: 160,
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.home,
                              size: 40,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                ),

                /// TAG (listing type)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(5),
                      ),
                    ),
                    child: Text(
                      item.purpose == 'sale'
                          ? 'For Sale'
                          : (item.listingType?.name ?? 'For Rent'),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                /// FAVORITE ICON
                Positioned(
                  top: 10,
                  right: 10,
                  child: /*Obx(
                    () =>*/ GestureDetector(
                    onTap: () {
                      c.addFavoritesListing(item.listingId.toString());
                    },
                    child: /*item.favCount == 1
                          ? */ SvgPicture.asset(
                      ProjectImages.likeTrendingStay,
                      width: 22,
                      height: 22,
                    ),
                    // : SvgPicture.asset(
                    //     ProjectImages.disLike,
                    //     width: 22,
                    //     height: 22,
                    //   ),
                  ),
                  /*),*/
                ),
                /*Positioned(
                  top: 10,
                  right: 10,
                  child: SvgPicture.asset(
                    ProjectImages.likeTrendingStay, // already in wishlist
                    width: 22,
                    height: 22,
                  ),
                ),*/
              ],
            ),

            /// DETAILS
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: InkWell(
                onTap: () {
                  c.onPropertyTapNew(item.listingId.toString());
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.purpose == 'sale'
                              ? '${item.currency ?? 'XAF'} ${ListingUtils.formatPriceNumber(item.salePrice)}'
                              : 'XAF ${formatPrice(item.rentPrice)}/${formatRentUnit(item.rentPriceUnit)}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColor.blackColor,
                          ),
                        ),
                        const Spacer(),
                        if (item.purpose == 'sale')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              ListingUtils.formatSaleStatus(item.saleStatus),
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          )
                        else ...[
                          const Icon(
                            Icons.star,
                            color: Color(0xffFBBF24),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item.reviewsCount ?? 0} reviews',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColor.textColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        SvgPicture.asset(
                          ProjectImages.location,
                          width: 12,
                          height: 12,
                          color: AppColor.textColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address1 ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AppColor.textColor,
                              fontWeight: FontWeight.w500,
                            ),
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
      ),
    );
  }

  // Widget _wishlistCard(SaveBookingListController c, TenantWishlistItem item) {
  //   return GestureDetector(
  //     onTap: () => c.openPropertyDetail(item),
  //     child: Container(
  //       decoration: BoxDecoration(
  //         // color: AppColor.whiteColor,
  //         // borderRadius: BorderRadius.circular(10),
  //         // boxShadow: [
  //         //   BoxShadow(
  //         //     color: Colors.black.withOpacity(0.06),
  //         //     blurRadius: 8,
  //         //     offset: const Offset(0, 2),
  //         //   ),
  //         // ],
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Stack(
  //             children: [
  //               ClipRRect(
  //                 borderRadius:  BorderRadius.circular(5),
  //                 // borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
  //                 child: Image.asset(
  //                   item.imageAsset,
  //                   width: double.infinity,
  //                   height: 160,
  //                   fit: BoxFit.cover,
  //                 ),
  //               ),
  //               Positioned(
  //                 top: 0,
  //                 left: 0,
  //                 child: Container(
  //                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  //                   decoration:  BoxDecoration(
  //                     color: AppColor.primaryColor,
  //                     borderRadius: BorderRadius.only(
  //                       topLeft: Radius.circular(5),
  //                     ),
  //                   ),
  //                   child: Text(
  //                     item.tag,
  //                     style: GoogleFonts.poppins(
  //                       color: Colors.white,
  //                       fontSize: 9,
  //                       fontWeight: FontWeight.w600,
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //               Positioned(
  //                 top: 10,
  //                 right: 10,
  //                 child: Obx(
  //                   () => GestureDetector(
  //                     onTap: () => c.toggleFavorite(item),
  //                     child: item.isFavorite.value
  //                         ? SvgPicture.asset(
  //                             ProjectImages.likeTrendingStay,
  //                             width: 22,
  //                             height: 22,
  //                           )
  //                         : SvgPicture.asset(
  //                             ProjectImages.disLike,
  //                             width: 22,
  //                             height: 22,
  //                           ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Row(
  //                   children: [
  //                     Text(
  //                       '${item.price}/Month',
  //                       style: GoogleFonts.poppins(
  //                         fontSize: 12,
  //                         fontWeight: FontWeight.w500,
  //                         color: AppColor.blackColor,
  //                       ),
  //                     ),
  //                     const Spacer(),
  //                     const Icon(Icons.star, color: Color(0xffFBBF24), size: 16),
  //                     const SizedBox(width: 4),
  //                     Text(
  //                       '${item.rating} (${item.reviewCount})',
  //                       style: GoogleFonts.poppins(
  //                         fontSize: 10,
  //                         fontWeight: FontWeight.w500,
  //                         color: AppColor.textColor,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 const SizedBox(height: 6),
  //                 Text(
  //                   item.title,
  //                   style: GoogleFonts.poppins(
  //                     fontSize: 11,
  //                     fontWeight: FontWeight.w500,
  //                     color: AppColor.textColor,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 6),
  //                 Row(
  //                   children: [
  //                     SvgPicture.asset(
  //                       ProjectImages.location,
  //                       width: 12,
  //                       height: 12,
  //                       color: AppColor.textColor,
  //                     ),
  //                     const SizedBox(width: 4),
  //                     Expanded(
  //                       child: Text(
  //                         item.address,
  //                         maxLines: 1,
  //                         overflow: TextOverflow.ellipsis,
  //                         style: GoogleFonts.poppins(
  //                           fontSize: 10,
  //                           color: AppColor.textColor,
  //                           fontWeight: FontWeight.w500,
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}

String formatPrice(String? price) {
  final value = double.tryParse(price ?? '');
  if (value == null) return '--';

  return value == value.toInt() ? value.toInt().toString() : value.toString();
}

String formatRentUnit(String? unit) {
  switch (unit) {
    case 'per_month':
      return 'Month';
    case 'per_week':
      return 'Week';
    case 'per_day':
      return 'Day';
    default:
      return 'Month';
  }
}
