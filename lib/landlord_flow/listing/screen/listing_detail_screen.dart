import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/listing/controller/listing_detail_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';

import '../model/view_listing_model.dart';

class ListingDetailScreen extends StatelessWidget {
  ListingDetailScreen({super.key});

  final ListingDetailController controller = Get.put(ListingDetailController());

  @override
  Widget build(BuildContext context) {
    // final d = controller.detail;
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: InkWell(
          onTap: Get.back,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: SvgPicture.asset(
              ProjectImages.arrowBack,
              width: 15,
              height: 15,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          'View Listings',
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: SvgPicture.asset(
              ProjectImages.shareListing,
              width: 15,
              height: 15,
            ),
          ),
        ],
      ),
      body: Obx(() {
        // Loading state
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
              strokeWidth: 3,
            ),
          );
        }

        final d = controller.listingDetail.value;

        // No data state
        if (d == null) {
          return Center(
            child: Text(
              'No data found',
              style: GoogleFonts.poppins(
                color: AppColor.textColor,
                fontSize: 14,
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summaryCard(d),
              const SizedBox(height: 12),
              _statsRow(d),
              const SizedBox(height: 12),
              _propertyDetailsCard(d),
              const SizedBox(height: 16),
              _recentInquiriesSection(d),
            ],
          ),
        );
      }),
    );
    //   Scaffold(
    //   backgroundColor: const Color(0xffF9FAFB),
    //   appBar: AppBar(
    //     backgroundColor: AppColor.whiteColor,
    //     elevation: 0,
    //     scrolledUnderElevation: 0,
    //     automaticallyImplyLeading: false,
    //     leading: InkWell(
    //       onTap: Get.back,
    //       child: Padding(
    //         padding: const EdgeInsets.all(18),
    //         child: SvgPicture.asset(
    //           ProjectImages.arrowBack,
    //           width: 15,
    //           height: 15,
    //         ),
    //       ),
    //     ),
    //     centerTitle: true,
    //     title: Text(
    //       'View Listings',
    //       style: GoogleFonts.poppins(
    //         color: AppColor.textColor,
    //         fontSize: 15,
    //         fontWeight: FontWeight.w600,
    //       ),
    //     ),
    //     actions: [
    //       Padding(
    //         padding: const EdgeInsets.only(right: 15),
    //         child: SvgPicture.asset(
    //           ProjectImages.shareListing,
    //           width: 15,
    //           height: 15,
    //         ),
    //       ),
    //       // IconButton(
    //       //   icon: Icon(Icons.ios_share_outlined, color: AppColor.textColor, size: 22),
    //       //   onPressed: controller.onShare,
    //       // ),
    //     ],
    //   ),
    //   body: SingleChildScrollView(
    //     padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         _summaryCard(d),
    //         const SizedBox(height: 12),
    //         _statsRow(d),
    //         const SizedBox(height: 12),
    //         _propertyDetailsCard(d, controller),
    //         const SizedBox(height: 16),
    //         _recentInquiriesSection(d, controller),
    //       ],
    //     ),
    //   ),
    // );
  }

  // Widget _summaryCard(ListingDetailData d) {
  //   return _cardShell(
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         ClipRRect(
  //           borderRadius: BorderRadius.circular(8),
  //           child: Stack(
  //             children: [
  //               Image.asset(
  //                 d.imagePath,
  //                 width: 140,
  //                 height: 150,
  //                 fit: BoxFit.cover,
  //               ),
  //               Positioned(
  //                 right: 4,
  //                 bottom: 4,
  //                 child: Container(
  //                   padding: const EdgeInsets.symmetric(
  //                     horizontal: 6,
  //                     vertical: 2,
  //                   ),
  //                   decoration: BoxDecoration(
  //                     color: Color(0xff554b46),
  //                     // color: Colors.black.withOpacity(0.55),
  //                     borderRadius: BorderRadius.circular(4),
  //                   ),
  //                   child: Text(
  //                     d.imageBadge,
  //                     style: GoogleFonts.poppins(
  //                       color: Colors.white,
  //                       fontSize: 9,
  //                       fontWeight: FontWeight.w600,
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Container(
  //                 width: 60,
  //                 padding: const EdgeInsets.symmetric(
  //                   horizontal: 5,
  //                   vertical: 3,
  //                 ),
  //                 decoration: BoxDecoration(
  //                   color: const Color(0xffEDF6FC),
  //                   borderRadius: BorderRadius.circular(25),
  //                 ),
  //                 child: Row(
  //                   mainAxisAlignment: MainAxisAlignment.center,
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: [
  //                     Icon(Icons.circle, color: Color(0xff1AA76C), size: 5),
  //                     Text(
  //                       d.statusLabel,
  //                       style: GoogleFonts.poppins(
  //                         color: AppColor.primaryColor,
  //                         fontSize: 10,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               const SizedBox(height: 6),
  //               Text(
  //                 d.title,
  //                 style: GoogleFonts.poppins(
  //                   color: AppColor.blackColor,
  //                   fontSize: 13,
  //                   fontWeight: FontWeight.w600,
  //                 ),
  //               ),
  //               const SizedBox(height: 4),
  //               Row(
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 mainAxisAlignment: MainAxisAlignment.start,
  //                 children: [
  //                   SvgPicture.asset(
  //                     ProjectImages.location,
  //                     width: 15,
  //                     height: 15,
  //                     color: AppColor.textColor,
  //                   ),
  //                   const SizedBox(width: 4),
  //                   Expanded(
  //                     child: Text(
  //                       d.location,
  //                       style: GoogleFonts.poppins(
  //                         color: AppColor.textColor,
  //                         fontSize: 11,
  //                         fontWeight: FontWeight.w500,
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               // const SizedBox(height: 4),
  //               Divider(color: AppColor.textColor, thickness: 0),
  //               Text(
  //                 d.price,
  //                 style: GoogleFonts.poppins(
  //                   color: AppColor.primaryColor,
  //                   fontSize: 15,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //               const SizedBox(height: 2),
  //               Text(
  //                 d.securityDeposit,
  //                 style: GoogleFonts.poppins(
  //                   color: AppColor.textColor,
  //                   fontSize: 12,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _summaryCard(ViewListingDataModel d) {
    final imageUrl = controller.mainImageUrl;

    return _cardShell(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                       AppConstant.imageUrl + imageUrl,
                        width: 140,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          ProjectImages.listingDetail,
                          width: 140,
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        ProjectImages.listingDetail,
                        width: 140,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff554b46),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      controller.imageBadge,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffEDF6FC),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.circle,
                        color: Color(0xff1AA76C),
                        size: 5,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        controller.statusLabel,
                        style: GoogleFonts.poppins(
                          color: AppColor.primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  d.title ?? 'N/A',
                  style: GoogleFonts.poppins(
                    color: AppColor.blackColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SvgPicture.asset(
                      ProjectImages.location,
                      width: 15,
                      height: 15,
                      color: AppColor.textColor,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        controller.location,
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(color: AppColor.textColor, thickness: 0),
                Text(
                  controller.price,
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Security Deposit : XAF ${(double.tryParse(d.securityDeposit?.toString() ?? '')?.toInt().toString()) ?? d.securityDeposit ?? 'N/A'}',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                // Text('Security Deposit : \$${d.securityDeposit ?? 'N/A'}',
                //     style: GoogleFonts.poppins(
                //         color: AppColor.textColor,
                //         fontSize: 11,
                //         fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsRow(ViewListingDataModel d) {
    return _cardShell(
      child: Row(
        children: [
          Expanded(
            child: _statCell(
              icon: ProjectImages.view,
              iconColor: AppColor.primaryColor,
              value: '${d.viewsCount ?? 0}',
              label: 'Views',
            ),
          ),
          const SizedBox(width: 10),
          _statDivider(),
          const SizedBox(width: 10),
          Expanded(
            child: _statCell(
              icon: ProjectImages.inquires,
              iconColor: AppColor.primaryColor,
              value: '${d.enquiriesCount ?? 0}',
              label: 'Inquiries',
            ),
          ),
          const SizedBox(width: 10),
          _statDivider(),
          const SizedBox(width: 10),
          Expanded(
            child: _statCell(
              icon: ProjectImages.favIcon,
              iconColor: const Color(0xffEF4444),
              value: '${d.favCount ?? 0}',
              label: 'Favorites',
            ),
          ),
          const SizedBox(width: 10),
          _statDivider(),
          const SizedBox(width: 10),
          Expanded(
            child: _statCell(
              icon: ProjectImages.share,
              iconColor: const Color(0xff7C3AED),
              value: '${d.reviewsCount ?? 0}',
              label: 'Reviews',
            ),
          ),
        ],
      ),
    );
  }

  // Widget _statsRow(ListingDetailData d) {
  //   return _cardShell(
  //     child: Row(
  //       children: [
  //         Expanded(
  //           child: _statCell(
  //             icon: ProjectImages.view,
  //             iconColor: AppColor.primaryColor,
  //             value: '${d.views}',
  //             label: 'Views',
  //           ),
  //         ),
  //         SizedBox(width: 10),
  //         _statDivider(),
  //         SizedBox(width: 10),
  //         Expanded(
  //           child: _statCell(
  //             icon: ProjectImages.inquires,
  //             iconColor: AppColor.primaryColor,
  //             value: '${d.inquiries}',
  //             label: 'Inquiries',
  //           ),
  //         ),
  //
  //         SizedBox(width: 10),
  //         _statDivider(),
  //         SizedBox(width: 10),
  //
  //         Expanded(
  //           child: _statCell(
  //             icon: ProjectImages.favIcon,
  //             iconColor: const Color(0xffEF4444),
  //             value: '${d.favorites}',
  //             label: 'Favorites',
  //           ),
  //         ),
  //
  //         SizedBox(width: 10),
  //         _statDivider(),
  //         SizedBox(width: 10),
  //
  //         Expanded(
  //           child: _statCell(
  //             icon: ProjectImages.share,
  //             iconColor: const Color(0xff7C3AED),
  //             value: '${d.shares}',
  //             label: 'Shares',
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  ///
  Widget _statDivider() {
    return Container(width: 1, height: 30, color: AppColor.greyColor);
  }

  Widget _cardShell({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(7),
        // border: Border.all(color: const Color(0xffE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.04),
        //     blurRadius: 8,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
      ),
      child: child,
    );
  }

  Widget _statCell({
    required String icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(icon, width: 12, height: 12, color: iconColor),

        const SizedBox(width: 6),

        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Label
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: AppColor.textColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          /// Value
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: AppColor.textColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  ///
  //   Widget _propertyDetailsCard(ListingDetailData d, ListingDetailController c) {
  //     return _cardShell(
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             children: [
  //               // Container(
  //               //   padding: const EdgeInsets.all(8),
  //               //   decoration: BoxDecoration(
  //               //     color: const Color(0xffEDF6FC),
  //               //     borderRadius: BorderRadius.circular(8),
  //               //   ),
  //               //   child: SvgPicture.asset(
  //               //     ProjectImages.myListingLandlordHome,
  //               //     width: 18,
  //               //     height: 18,
  //               //     colorFilter: ColorFilter.mode(AppColor.primaryColor, BlendMode.srcIn),
  //               //   ),
  //               // ),
  //               SvgPicture.asset(
  //                 ProjectImages.propertyDetails,
  //                 width: 20,
  //                 height: 20,
  //               ),
  //               const SizedBox(width: 10),
  //               Text(
  //                 'Property Details',
  //                 style: GoogleFonts.poppins(
  //                   color: AppColor.textColor,
  //                   fontSize: 13,
  //                   fontWeight: FontWeight.w700,
  //                 ),
  //               ),
  //             ],
  //           ),
  //           const SizedBox(height: 14),
  //           _detailRow('Property Type', d.propertyType),
  //           _detailRow('Furnishing Status', d.furnishing),
  //           _detailRow('Property Area', d.area),
  //           _detailRow('Rent Price', d.rentPrice),
  //           _detailRow('Security Deposit', d.depositDetail),
  //           _detailRow('Available From', d.availableFrom),
  //           // const SizedBox(height: 12),
  //           const SizedBox(height: 10),
  //           Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //
  //               /// Title
  //               SizedBox(
  //                 width: 140,
  //                 child: Text(
  //                   'Amenities',
  //                   style: GoogleFonts.poppins(
  //                     color: AppColor.textColor,
  //                     fontSize: 12,
  //                     fontWeight: FontWeight.w500,
  //                   ),
  //                 ),
  //               ),
  //
  //               /// Amenities Icons + More
  //               Expanded(
  //                 child: Wrap(
  //                   crossAxisAlignment: WrapCrossAlignment.center,
  //                   spacing: 8,
  //                   runSpacing: 8,
  //                   children: [
  //
  //                     ...d.amenityIcons.take(6).map(
  //                           (icon) => SvgPicture.asset(
  //                         icon,
  //                         width: 22,
  //                         height: 22,
  //                       ),
  //                     ),
  //
  //                     GestureDetector(
  //                       // onTap: c.onMoreAmenities,
  //                       child: Text(
  //                         '+${d.moreAmenitiesCount} More',
  //                         style: GoogleFonts.poppins(
  //                           color: AppColor.textColor,
  //                           fontSize: 11,
  //                           fontWeight: FontWeight.w500,
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           )
  //           // Row(
  //           //   children: [
  //           //     Text(
  //           //       'Amenities',
  //           //       style: GoogleFonts.poppins(
  //           //         color: AppColor.textColor,
  //           //         fontSize: 13,
  //           //         fontWeight: FontWeight.w500,
  //           //       ),
  //           //     ),
  //           //     ...d.amenityIcons
  //           //         .take(6)
  //           //         .map(
  //           //           (icon) => Padding(
  //           //             padding: const EdgeInsets.only(right: 8),
  //           //             child: SvgPicture.asset(icon, width: 25, height: 25),
  //           //           ),
  //           //         ),
  //           //     GestureDetector(
  //           //       onTap: c.onMoreAmenities,
  //           //       child: Text(
  //           //         '+${d.moreAmenitiesCount} More',
  //           //         style: GoogleFonts.poppins(
  //           //           color: AppColor.textColor,
  //           //           fontSize: 10,
  //           //           fontWeight: FontWeight.w500,
  //           //         ),
  //           //       ),
  //           //     ),
  //           //   ],
  //           // ),
  //         ],
  //       ),
  //     );
  //   }
  Widget _propertyDetailsCard(ViewListingDataModel d) {
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                ProjectImages.propertyDetails,
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 10),
              Text(
                'Property Details',
                style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _detailRow(
            'Property Type',
            d.propertyType?.name ?? d.roomDetails ?? 'N/A',
          ),
          // _detailRow('Furnishing Status', d.furnishingStatus ?? 'N/A'),
          _detailRow(
            'Furnishing Status',
            d.furnishingStatus != null && d.furnishingStatus!.isNotEmpty
                ? d.furnishingStatus![0].toUpperCase() +
                      d.furnishingStatus!.substring(1).toLowerCase()
                : 'N/A',
          ),
          _detailRow(
            'Property Area',
            '${(double.tryParse(d.propertyArea?.toString() ?? '')?.toInt().toString()) ?? d.propertyArea ?? 'N/A'} ${d.propertyUnit ?? ''}',
          ),
          _detailRow(
            'Rent Price',
            'XAF ${(double.tryParse(d.rentPrice?.toString() ?? '')?.toInt().toString()) ?? d.rentPrice ?? 'N/A'}',
          ),
          _detailRow(
            'Security Deposit',
            'XAF ${(double.tryParse(d.securityDeposit?.toString() ?? '')?.toInt().toString()) ?? d.securityDeposit ?? 'N/A'}',
          ),
          _detailRow('Available From', controller.availableFromFormatted),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Title
              SizedBox(
                width: 140,
                child: Text(
                  'Amenities',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              /// Amenities Icons + More
              d.amenities!.isEmpty || d.amenities==null?
                  Text("No Amenities Found",
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                  :
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [

                    ...d.amenities!.map(
                      (item) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: SvgPicture.network(
                          item.icon.toString(),
                          width: 22,
                          height: 22,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ),
                    // GestureDetector(
                    //   // onTap: c.onMoreAmenities,
                    //   child: Text(
                    //     '+${d.moreAmenitiesCount} More',
                    //     style: GoogleFonts.poppins(
                    //       color: AppColor.textColor,
                    //       fontSize: 11,
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recentInquiriesSection(ViewListingDataModel d) {
    // Inquiries alag API se aayengi — abhi count dikhao
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Recent Inquiries',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: controller.onViewAllInquiries,
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  color: AppColor.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // ✅ Inquiry count show karo (detail API mein inquiry list nahi aati)
        if ((d.enquiriesCount ?? 0) == 0)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No inquiries yet',
                style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 13,
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColor.whiteColor,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54.withOpacity(0.2),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  color: AppColor.primaryColor,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  '${d.enquiriesCount} inquiries received',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: controller.onViewAllInquiries,
                  child: Text(
                    'View',
                    style: GoogleFonts.poppins(
                      color: AppColor.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Widget _recentInquiriesSection(
  //   ListingDetailData d,
  //   ListingDetailController c,
  // ) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Row(
  //         children: [
  //           Text(
  //             'Recent Inquiries',
  //             style: GoogleFonts.poppins(
  //               color: AppColor.blackColor,
  //               fontSize: 13,
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //           const Spacer(),
  //           GestureDetector(
  //             // onTap: c.onViewAllInquiries,
  //             child: Text(
  //               'View All',
  //               style: GoogleFonts.poppins(
  //                 color: AppColor.primaryColor,
  //                 fontSize: 12,
  //                 fontWeight: FontWeight.w500,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 10),
  //       ...d.recentInquiries.map(
  //         (item) => Padding(
  //           padding: const EdgeInsets.only(bottom: 10),
  //           child: _inquiryCard(item, c),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _inquiryCard(RecentInquiryItem item, ListingDetailController c) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
        // border: Border.all(color: const Color(0xffE5E7EB)),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.04),
        //     blurRadius: 6,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(ProjectImages.chatPerson, height: 48, width: 48),
          // CircleAvatar(
          //   radius: 22,
          //   backgroundColor: AppColor.primaryColor.withOpacity(0.1),
          //   backgroundImage: AssetImage(ProjectImages.chatPerson),
          // ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.interestText,
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.timeAgo,
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: () => c.onChatInquiry(item.name),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.whiteColor,
                    borderRadius: BorderRadius.circular(5),
                    // border: Border.all(
                    //   color: AppColor.primaryColor.withOpacity(0.35),
                    // ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black54.withOpacity(0.2),
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        ProjectImages.msgBottom,
                        width: 14,
                        height: 14,
                        colorFilter: ColorFilter.mode(
                          AppColor.primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Chat',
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
              const SizedBox(width: 10),
              InkWell(
                // onTap: () => c.onCallInquiry(item),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor,
                    borderRadius: BorderRadius.circular(5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.greyColor.withOpacity(0.25),
                        blurRadius: 4,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        ProjectImages.call,
                        width: 12,
                        height: 12,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Call',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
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
    );
  }
}
