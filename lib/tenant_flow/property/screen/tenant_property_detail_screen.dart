import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_screen.dart';
import 'package:stay_prime/tenant_flow/dashboard/model/tenant_listing_model.dart';
import 'package:stay_prime/tenant_flow/inquiry_chat/controller/inquiry_chat_controller.dart';
import 'package:stay_prime/tenant_flow/inquiry_chat/screen/inquiry_chat_screen.dart';
import 'package:stay_prime/tenant_flow/property/controller/tenant_property_detail_controller.dart';
import 'package:stay_prime/tenant_flow/property/model/tenant_listing_detail_model.dart';
import 'package:stay_prime/tenant_flow/widgets/tenant_design_calendar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';
import 'package:url_launcher/url_launcher.dart';

import '../model/get_listing_review_model.dart';

class TenantPropertyDetailScreen extends StatelessWidget {
  TenantPropertyDetailScreen({super.key});

  final TenantPropertyDetailController controller = Get.put(
    TenantPropertyDetailController(),
  );

  @override
  Widget build(BuildContext context) {
    final c = controller;
    const double imageHeight = 260;
    const double galleryHeight = 70;

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      bottomNavigationBar: _bottomBar(c),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ),
                );
              }

              final item = controller.listingDetail.value;

              if (item == null) {
                return const Center(child: Text('No Data Found'));
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _imageHeader(context, c),
                  Transform.translate(
                    offset: const Offset(0, -25),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.whiteColor,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(25),
                          topLeft: Radius.circular(25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 40),
                          if (item.purpose == 'sale') ...[
                            SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.saleStatus == 'sold'
                                        ? const Color(0xffFEE2E2)
                                        : item.saleStatus == 'under_offer'
                                            ? const Color(0xffFEF3C7)
                                            : AppColor.primaryColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    ListingUtils.formatSaleStatus(item.saleStatus),
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: item.saleStatus == 'sold'
                                          ? const Color(0xffDC2626)
                                          : item.saleStatus == 'under_offer'
                                              ? const Color(0xffD97706)
                                              : AppColor.primaryColor,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'Ref: ${item.listingId ?? ''}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xff6B7280),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${item.currency ?? 'XAF'} ${ListingUtils.formatPriceNumber(item.salePrice)}',
                              style: GoogleFonts.poppins(
                                color: AppColor.primaryColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ] else
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'XAF ${double.tryParse(item.rentPrice ?? "0")?.toInt() ?? 0}',
                                      style: GoogleFonts.poppins(
                                        color: AppColor.primaryColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      "/${(item.rentPriceUnit ?? 'Month').replaceAll('per_', '').capitalizeFirst}",
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xff666666),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF4F7FF),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            color: Color(0xffFBBF24),
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            item.reviewsCount.toString(),
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: AppColor.textColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '${item.reviewsCount.toString()} reviews',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: AppColor.textColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                          Text(
                            // "Modern Room Near 75 Howard Street",
                            item.title.toString(),
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColor.textColor,
                            ),
                          ),
                          const SizedBox(height: 6),

                          Row(
                            children: [
                              SvgPicture.asset(
                                ProjectImages.location,
                                width: 14,
                                height: 14,
                                color: AppColor.textColor,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  item.address1.toString(),
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColor.textColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _featuresRow(c, item),
                          if (item.purpose == 'sale' &&
                              item.videoUrl != null &&
                              item.videoUrl!.trim().isNotEmpty) ...[
                            const SizedBox(height: 14),
                            InkWell(
                              onTap: () async {
                                final uri = Uri.tryParse(item.videoUrl!.trim());
                                if (uri != null && await canLaunchUrl(uri)) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.primaryColor.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColor.primaryColor.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.play_circle_outline,
                                      color: AppColor.primaryColor,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Watch Property Video',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          _mapSnippet(item),
                          if (item.purpose == 'sale' &&
                              ((item.landUseType ?? '').isNotEmpty ||
                                  (item.roadAccess ?? '').isNotEmpty ||
                                  (item.utilities?.isNotEmpty ?? false) ||
                                  (item.titleSurveyInfo ?? '').isNotEmpty)) ...[
                            const SizedBox(height: 16),
                            _saleSpecsSection(context, item),
                          ],
                          const SizedBox(height: 16),
                          Container(
                            width: MediaQuery.of(context).size.width,
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.whiteColor,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColor.blackColor.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: Offset(5, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'About this space',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.textColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.about.toString(),
                                  // TenantPropertyDetailController.aboutText,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColor.textColor,
                                    fontWeight: FontWeight.w500,
                                    height: 1.5,
                                  ),
                                ),
                                // TextButton(
                                //   onPressed: () {},
                                //   child: Text(
                                //     'Read More',
                                //     style: GoogleFonts.poppins(
                                //       color: AppColor.primaryColor,
                                //       fontWeight: FontWeight.w600,
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _amenitiesSection(c),
                          const SizedBox(height: 20),
                          _hostSection(item),
                          if (item.purpose == 'sale') ...[
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => _showReportDialog(context, c),
                                icon: const Icon(
                                  Icons.flag_outlined,
                                  size: 16,
                                  color: Color(0xff6B7280),
                                ),
                                label: Text(
                                  'Report this listing',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xff6B7280),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 80),
                          ] else ...[
                            const SizedBox(height: 20),
                            _reviewsSection(c),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Availability & Move',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.textColor,
                                      ),
                                    ),
                                    Text(
                                      'This property is ready for move-in on the date\nmentioned below.',
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w500,
                                        color: AppColor.textColor,
                                      ),
                                    ),
                                  ],
                                ),
                                Image.asset(
                                  ProjectImages.calendarImg,
                                  width: 70,
                                  height: 55,
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),
                            _availabilityFields(c),
                            const SizedBox(height: 80),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
            Positioned(
              // top: imageHeight - (galleryHeight / 2),
              top: MediaQuery.of(context).size.height * 0.28,
              // top: 220,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 70,
                  child: Obx(() {
                    final int slotCount = c.imageUrls.length >= 4 ? 4 : 3;

                    return Row(
                      key: const ValueKey('detail_thumbnail_strip'),
                      children: List.generate(slotCount, (i) {
                        final bool hasImage = i < c.imageUrls.length;
                        final bool isLast = i == 3 && c.imageUrls.length > 4;
                        final int remainingCount = c.imageUrls.length - 4;
                        final String imageUrl = hasImage
                            ? (c.imageUrls[i].startsWith('http')
                                ? c.imageUrls[i]
                                : '${AppConstant.imageUrl}${c.imageUrls[i]}')
                            : '';

                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: i == slotCount - 1 ? 0 : 10,
                            ),
                            child: GestureDetector(
                              onTap: hasImage
                                  ? () => c.imageIndex.value = i
                                  : null,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: hasImage
                                      ? Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                return Container(
                                                  color: Colors.grey.shade200,
                                                  child: const Center(
                                                    child: Icon(
                                                      Icons
                                                          .image_not_supported_outlined,
                                                      size: 28,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                            if (isLast)
                                              Container(
                                                color: Colors.black
                                                    .withValues(alpha: 0.45),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  '+$remainingCount',
                                                  style: GoogleFonts.poppins(
                                                    color: Colors.white,
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        )
                                      : Container(
                                          key: ValueKey(
                                            'thumbnail_placeholder_$i',
                                          ),
                                          color: Colors.grey.shade200,
                                          child: const Center(
                                            child: Icon(
                                              Icons.image_not_supported_outlined,
                                              size: 28,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageHeader(BuildContext context, TenantPropertyDetailController c) {
    return Stack(
      children: [
        SizedBox(
          height: 280,
          width: double.infinity,
          child: Obx(() {
            if (c.imageUrls.isEmpty) {
              return Container(
                color: Colors.grey.shade200,
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              );
            }
            return PageView.builder(
              itemCount: c.imageUrls.length,
              onPageChanged: (i) => c.imageIndex.value = i,
              itemBuilder: (context, i) {
                final imagePath = c.imageUrls[i];
                final imageUrl = imagePath.startsWith('http')
                    ? imagePath
                    : '${AppConstant.imageUrl}$imagePath';

                return Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }),
          /*PageView.builder(
            itemCount: c.imageUrls.length,
            // itemCount: c.galleryImages.length,
            onPageChanged: (i) => c.imageIndex.value = i,
            itemBuilder: (_, i) =>
                Image.network(
                 AppConstant.imageUrl+ c.imageUrls[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey),
                )
                // Image.asset(c.galleryImages[i], fit: BoxFit.cover),
          ),*/
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: Get.back,
                ),
                const Spacer(),
                Text(
                  'Details',
                  style: TextStyle(
                    color: AppColor.whiteColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                // _circleBtn(Icons.ios_share, () {}),
                InkWell(
                  onTap: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text:
                            '''
Check out this property!

${c.listingDetail.value!.title}
📍 ${c.listingDetail.value!.address1}

${AppConstant.baseUrl}${AppConstant.tenantListings}/${c.listingDetail.value!.listingId}
''',
                      ),
                    );
                  },
                  child: SvgPicture.asset(
                    ProjectImages.shareProperty,
                    width: 28,
                    height: 28,
                  ),
                ),
                const SizedBox(width: 8),
                Obx(() {
                  final isFav = controller.isListingFavorited(c.listingDetail.value!.listingId.toString());
                  return InkWell(
                    onTap: () => c.addFavoritesListing(c.listingDetail.value!.listingId.toString()),
                    child: isFav
                        ? SvgPicture.asset(ProjectImages.likeTrendingStay, width: 28, height: 28)
                        : SvgPicture.asset(ProjectImages.disLike, width: 28, height: 28),
                  );
                })
                // Obx(
                //   () => c.listingDetail.value?.favCount == 1
                //       // () => c.isFavorite.value
                //       ? InkWell(
                //           onTap: () {
                //             c.addFavoritesListing(
                //               c.listingDetail.value!.listingId.toString(),
                //             );
                //           },
                //           // onTap: c.toggleFavorite,
                //           child: SvgPicture.asset(
                //             ProjectImages.likeTrendingStay,
                //             width: 28,
                //             height: 28,
                //           ),
                //         )
                //       : InkWell(
                //           onTap: () {
                //             c.addFavoritesListing(
                //               c.listingDetail.value!.listingId.toString(),
                //             );
                //           },
                //           // onTap: c.toggleFavorite,
                //           child: SvgPicture.asset(
                //             ProjectImages.disLike,
                //             width: 28,
                //             height: 28,
                //           ),
                //         ),
                // ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap, {Color? iconColor}) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 18, color: iconColor ?? AppColor.textColor),
        ),
      ),
    );
  }

  Widget _featuresRow(
    TenantPropertyDetailController c,
    TenantListingDetailDataModel item,
  ) {
    if (item.purpose == 'sale') {
      return Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.spaceAround,
        children: [
          if (item.bedrooms != null)
            _feature(ProjectImages.room, '${item.bedrooms} Beds'),
          if (item.bathrooms != null)
            _feature(ProjectImages.bath, '${item.bathrooms} Bath'),
          _feature(
            ProjectImages.home,
            '${double.tryParse(item.propertyArea ?? "0")?.toInt() ?? 0} ${item.propertyUnit ?? "sqm"}',
          ),
          _feature(
            ProjectImages.room,
            ListingUtils.formatSellerType(item.sellerType),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _feature(ProjectImages.room, item.roomDetails.toString()),
        // _feature(ProjectImages.room, c.beds),
        SizedBox(
          height: 10,
          child: VerticalDivider(
            color: AppColor.blackColor,
            thickness: 1,
            width: 1,
          ),
        ),
        _feature(ProjectImages.bath, "${item.bathrooms} Bath"),
        SizedBox(
          height: 10,
          child: VerticalDivider(
            color: AppColor.blackColor,
            thickness: 1,
            width: 1,
          ),
        ),
        _feature(
          ProjectImages.home,
          '${double.tryParse(item.propertyArea ?? "0")?.toInt() ?? 0} ${item.propertyUnit ?? ""}',
          // "${item.propertyArea} ${item.propertyUnit}",
        ),
        SizedBox(
          height: 10,
          child: VerticalDivider(
            color: AppColor.blackColor,
            thickness: 1,
            width: 1,
          ),
        ),
        _feature(
          ProjectImages.room,
          item.furnishingStatus.toString().capitalizeFirst.toString(),
        ),
      ],
    );
  }

  Widget _feature(String icon, String label) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          color: AppColor.blackColor,
          width: 12,
          height: 12,
        ),
        // Icon(icon, color: AppColor.primaryColor, size: 22),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _mapSnippet(TenantListingDetailDataModel item) {
    final lat = double.tryParse(item.latitude1 ?? '') ?? 37.7749;
    final lng = double.tryParse(item.longitude1 ?? '') ?? -122.4194;
    final point = LatLng(lat, lng);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(5, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 90,
              width: 130,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: point,
                  // initialCenter: LatLng(37.7749, -122.4194),
                  initialZoom: 14,
                  interactionOptions: InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.stayprime.stay_prime',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: point,
                        width: 32,
                        height: 32,
                        child: Icon(
                          Icons.location_on,
                          color: AppColor.primaryColor,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Near Market Street',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Short walk to public transits,\ncafes,restaurants and more.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColor.textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'View on map',
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _amenitiesSection(TenantPropertyDetailController c) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(5, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Amenities',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              // const Spacer(),
              // Obx(
              //   () => GestureDetector(
              //     onTap: c.toggleAmenities,
              //     child: Text(
              //       c.showAllAmenities.value ? 'View Less' : 'View all',
              //       style: GoogleFonts.poppins(
              //         color: AppColor.primaryColor,
              //         fontSize: 12,
              //         fontWeight: FontWeight.w600,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
          // const SizedBox(height: 12),
          Obx(() {
            final items = c.showAllAmenities.value
                ? c.allAmenities
                : c.previewAmenities;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 8,
                childAspectRatio: 0.6 / 0.5,
              ),
              itemCount: c.listingDetail.value!.amenities!.length,
              // itemCount: items.length,
              itemBuilder: (_, i) => Container(
                // width: 60,
                // height: 50,
                decoration: BoxDecoration(
                  color: AppColor.whiteColor,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.blackColor.withOpacity(0.1),
                      blurRadius: 5,
                      offset: Offset(5, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // SvgPicture.asset(items[i].iconPath, width: 13, height: 15,color: AppColor.textColor,),
                    SvgPicture.network(
                      c.listingDetail.value!.amenities![i].icon.toString(),
                      width: 13,
                      height: 15,
                      color: AppColor.textColor,
                      placeholderBuilder: (_) => const SizedBox(
                        width: 22,
                        height: 22,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),

                      errorBuilder: (context, error, stackTrace) {
                        return  SizedBox(
                          width: 22,
                          height: 22,
                          child: Icon(
                            Icons.image_not_supported,
                            size: 18,
                            color: AppColor.textColor,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.listingDetail.value!.amenities![i].name.toString(),
                      // items[i].label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                        color: AppColor.blackColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // Widget _hostSection() {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
  //     decoration: BoxDecoration(
  //         color: AppColor.whiteColor,
  //         borderRadius: BorderRadius.circular(10),
  //         boxShadow: [
  //           BoxShadow(
  //               color: AppColor.blackColor.withOpacity(0.1),
  //               blurRadius: 4,
  //               offset: Offset(5, 3)
  //           )
  //         ]
  //     ),
  //     child: Row(
  //       children: [
  //         CircleAvatar(
  //           radius: 28,
  //           backgroundImage: AssetImage(ProjectImages.personImg ),
  //         ),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Row(
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       Text(
  //                         'Steve Austin',
  //                         style: GoogleFonts.poppins(
  //                           fontSize: 14,
  //                           fontWeight: FontWeight.w600,
  //                           color: AppColor.textColor
  //                         ),
  //                       ),
  //                       const SizedBox(width: 6),
  //                       Text(
  //                         'Verified Landlord',
  //                         style: GoogleFonts.poppins(
  //                           fontSize: 8,
  //                           color: AppColor.primaryColor,
  //                           fontWeight: FontWeight.w500
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                     children: [
  //                       Text(
  //                         'Member since 2022 ',
  //                         style: GoogleFonts.poppins(
  //                           fontSize: 10,
  //                             color: AppColor.textColor,
  //                           fontWeight: FontWeight.w500
  //                         ),
  //                       ),
  //                       // SizedBox(width: 55,),
  //                       Container(
  //                         padding: EdgeInsets.symmetric(horizontal: 10,vertical: 5),
  //                         decoration: BoxDecoration(
  //                             borderRadius: BorderRadius.circular(2),
  //                             border: Border.all(
  //                                 color: AppColor.primaryColor,width: 1
  //                             )
  //                         ),
  //                         child: Text("View Profile",
  //                           style: TextStyle(
  //                               color: AppColor.primaryColor,
  //                               fontWeight: FontWeight.w500,fontSize: 9
  //                           ),
  //                         ),
  //                       )
  //                     ],
  //                   ),
  //                   Row(
  //                     children: [
  //                       Text(
  //                         'Responds Time :',
  //                         style: GoogleFonts.poppins(
  //                           fontSize: 10,
  //                             color: AppColor.textColor,
  //                           fontWeight: FontWeight.w600
  //                         ),
  //                       ),
  //                       Text(
  //                         ' Within a Few Hours',
  //                         style: GoogleFonts.poppins(
  //                           fontSize: 10,
  //                             color: AppColor.textColor,
  //                           fontWeight: FontWeight.w500
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //
  //             ],
  //           ),
  //         ),
  //
  //       ],
  //     ),
  //   );
  // }
  Widget _hostSection(TenantListingDetailDataModel item) {
    final owner = item.owner;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(5, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CircleAvatar(
          //   radius: 28,
          //   backgroundImage: AssetImage(ProjectImages.personImg),
          // ),
          ClipOval(
            child:
                owner!.profilePicUrl != null && owner.profilePicUrl!.isNotEmpty
                ? Image.network(
                   AppConstant.imageUrl + owner.profilePicUrl!,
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
          //   radius: 28,
          //   backgroundImage: owner?.profilePicUrl != null
          //       ? NetworkImage(AppConstant.imageUrl + owner!.profilePicUrl!)
          //       : AssetImage(ProjectImages.personImg) as ImageProvider,
          // ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// NAME + VERIFIED
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        owner?.name ?? 'Unknown',
                        //'Steve Austin',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textColor,
                        ),
                      ),
                    ),

                    // const SizedBox(width: 6),
                    Text(
                      'Verified Landlord',
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                /// MEMBER + BUTTON
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Member since ${item.createdAt?.substring(0, 4) ?? ''}',
                        // 'Member since 2022',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColor.textColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    // InkWell(
                    //   onTap: () {
                    //     print(item.owner!.profilePicUrl);
                    //     Get.to(() => ProfileScreen(
                    //       isViewOnly: true,
                    //       landlordId: item.owner!.id,
                    //       landlordName: item.owner!.name,
                    //       landlordPhoto: item.owner!.profilePicUrl,
                    //       landlordEmail: item.owner!.email,
                    //       landlordMobile: item.owner!.mobile,
                    //
                    //     ));
                    //   },
                    //   child: Container(
                    //     padding: const EdgeInsets.symmetric(
                    //       horizontal: 10,
                    //       vertical: 5,
                    //     ),
                    //     decoration: BoxDecoration(
                    //       borderRadius: BorderRadius.circular(2),
                    //       border: Border.all(
                    //         color: AppColor.primaryColor,
                    //         width: 1,
                    //       ),
                    //     ),
                    //     child: Text(
                    //       "View Profile",
                    //       style: GoogleFonts.poppins(
                    //         color: AppColor.primaryColor,
                    //         fontWeight: FontWeight.w500,
                    //         fontSize: 9,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),

                /// RESPONSE TIME
                Row(
                  children: [
                    Text(
                      'Responds Time :',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColor.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    Expanded(
                      child: Text(
                        ' Within a Few Hours',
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
                SizedBox(height: 8),
                item.stayType == 'short_stay'
                    ? Row(
                        children: [
                          InkWell(
                            onTap: () {
                              debugPrint(
                                'stayType===${item.stayType.toString()}',
                              );
                              debugPrint('enquiryId===${item.enquiryId}');
                              controller.enquiryPageCalling(
                                item.listingId.toString(),
                                item.owner!.name.toString(),
                                item.owner!.profilePicUrl.toString(),
                                item.title.toString(),
                                item.address1.toString(),
                                item.images!.first.imageUrl.toString(),
                                item.createdAt.toString(),
                                'enquiry',
                                true,
                                int.parse(item.owner!.id.toString()),
                                item.enquiryId ?? 0,
                              );

                              // Get.to(() => InquiryChatScreen(), arguments: {
                              //   'listingId': item.listingId.toString(),
                              //   'name': item.owner!.name.toString(),
                              //   'avatar': item.owner!.profilePicUrl.toString(),
                              //   'propertyTitle': item.title,
                              //   'address': item.address1,
                              //   'imageAsset': item.images!.first.imageUrl,
                              //   'checkIn': item.createdAt,
                              //   'whichCall': 'enquiry',
                              //   'isOnline': true,
                              //   'userId':item.owner!.id,
                              //   'enquiryId':item.enquiryId,
                              //   // Agar pehle se enquiry thi to ye bhi pass karo:
                              //   // 'enquiryId': existingEnquiryId,
                              // });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(
                                  color: AppColor.primaryColor,
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  "Inquiry",
                                  style: GoogleFonts.poppins(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 20),
                          InkWell(
                            onTap: () {
                              if (item.owner == null) return;
                              controller.viewLandlordProfile(
                                int.tryParse(item.owner?.id?.toString() ?? '') ??
                                    0,
                                item.owner?.name ?? '',
                                item.owner?.profilePicUrl ?? '',
                                item.owner?.email ?? '',
                                item.owner?.mobile ?? '',
                              );

                              // Get.to(() => ProfileScreen(
                              //   isViewOnly: true,
                              //   landlordId: item.owner!.id,
                              //   landlordName: item.owner!.name,
                              //   landlordPhoto: item.owner!.profilePicUrl,
                              //   landlordEmail: item.owner!.email,
                              //   landlordMobile: item.owner!.mobile,
                              // ));
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(
                                  color: AppColor.primaryColor,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                "View Profile",
                                style: GoogleFonts.poppins(
                                  color: AppColor.primaryColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : SizedBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _reviewsSection(TenantPropertyDetailController c) {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: AppColor.whiteColor,
  //       borderRadius: BorderRadius.circular(10),
  //       boxShadow: [
  //         BoxShadow(
  //           color: AppColor.blackColor.withOpacity(0.1),
  //           blurRadius: 4,
  //           offset: Offset(5, 3),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         /// TOP TITLE
  //         Row(
  //           children: [
  //             Text(
  //               'Reviews (18)',
  //               style: GoogleFonts.poppins(
  //                 fontSize: 12,
  //                 fontWeight: FontWeight.w600,
  //                 color: AppColor.textColor,
  //               ),
  //             ),
  //             const Spacer(),
  //             Text(
  //               'View all',
  //               style: GoogleFonts.poppins(
  //                 fontSize: 11,
  //                 fontWeight: FontWeight.w500,
  //                 color: AppColor.primaryColor,
  //               ),
  //             ),
  //           ],
  //         ),
  //
  //         const SizedBox(height: 20),
  //
  //         /// REVIEW CONTENT
  //         SingleChildScrollView(
  //           scrollDirection: Axis.horizontal,
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               /// LEFT RATING BOX
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       // const Icon(
  //                       //   Icons.star,
  //                       //   color: Color(0xffF59E0B),
  //                       //   size: 15,
  //                       // ),
  //                       SvgPicture.asset(
  //                         ProjectImages.ratingStar,
  //                         width: 15,
  //                         height: 15,
  //                       ),
  //                       const SizedBox(width: 6),
  //                       Text(
  //                         '4.9',
  //                         style: GoogleFonts.poppins(
  //                           fontSize: 16,
  //                           fontWeight: FontWeight.w500,
  //                           color: AppColor.textColor,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //
  //                   const SizedBox(height: 6),
  //
  //                   Text(
  //                     'Out of 5',
  //                     style: GoogleFonts.poppins(
  //                       fontSize: 10,
  //                       fontWeight: FontWeight.w500,
  //                       color: AppColor.textColor,
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 10),
  //
  //                   Row(
  //                     children: List.generate(
  //                       5,
  //                       (index) => Padding(
  //                         padding: const EdgeInsets.only(right: 2),
  //                         child: SvgPicture.asset(
  //                           ProjectImages.ratingStar,
  //                           width: 12,
  //                           height: 12,
  //                           color: index < 4
  //                               ? Color(0xffF59E0B)
  //                               : Color(0xffD3D3D3),
  //                         ),
  //
  //                         /*Icon(
  //                           Icons.star,
  //                           size: 20,
  //                           color: index < 4
  //                               ? const Color(0xffF59E0B)
  //                               : const Color(0xffD1D5DB),
  //                         ),*/
  //                       ),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 8),
  //
  //                   Text(
  //                     'Based on 18 reviews',
  //                     style: GoogleFonts.poppins(
  //                       fontSize: 10,
  //                       fontWeight: FontWeight.w500,
  //                       color: AppColor.textColor,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //
  //               const SizedBox(width: 18),
  //
  //               /// REVIEW CARDS
  //               Row(
  //                 children: List.generate(c.reviews.length, (index) {
  //                   final r = c.reviews[index];
  //
  //                   return Padding(
  //                     padding: const EdgeInsets.only(
  //                       right: 14,
  //                       top: 15,
  //                       left: 15,
  //                     ),
  //                     child: Column(
  //                       children: [
  //                         Container(
  //                           width: 170,
  //                           height: 155,
  //                           // padding: const EdgeInsets.all(14),
  //                           // decoration: BoxDecoration(
  //                           //     color: AppColor.whiteColor,
  //                           //     borderRadius: BorderRadius.circular(10),
  //                           //     boxShadow: [
  //                           //       BoxShadow(
  //                           //           color: AppColor.blackColor.withOpacity(0.1),
  //                           //           blurRadius: 4,
  //                           //           offset: Offset(5, 3)
  //                           //       )
  //                           //     ]
  //                           // ),
  //                           padding: EdgeInsets.symmetric(
  //                             horizontal: 10,
  //                             vertical: 10,
  //                           ),
  //                           decoration: BoxDecoration(
  //                             borderRadius: BorderRadius.circular(14),
  //                             // border: Border.all(
  //                             //   color: AppColor.greyColor,
  //                             // ),
  //                             color: Colors.white,
  //                             boxShadow: [
  //                               BoxShadow(
  //                                 color: AppColor.blackColor.withOpacity(0.2),
  //                                 blurRadius: 4,
  //                                 offset: Offset(5, 3),
  //                               ),
  //                             ],
  //                           ),
  //                           child: Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               /// USER INFO
  //                               Row(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 children: [
  //                                   CircleAvatar(
  //                                     radius: 22,
  //                                     backgroundImage: r.avatarAsset != null
  //                                         ? AssetImage(r.avatarAsset!)
  //                                         : null,
  //                                   ),
  //
  //                                   const SizedBox(width: 10),
  //
  //                                   Expanded(
  //                                     child: Column(
  //                                       crossAxisAlignment:
  //                                           CrossAxisAlignment.start,
  //                                       children: [
  //                                         Text(
  //                                           r.name,
  //                                           style: GoogleFonts.poppins(
  //                                             fontSize: 11,
  //                                             fontWeight: FontWeight.w600,
  //                                             color: AppColor.textColor,
  //                                           ),
  //                                         ),
  //
  //                                         const SizedBox(height: 2),
  //
  //                                         Row(
  //                                           children: [
  //                                             ...List.generate(
  //                                               4,
  //                                               (index) => const Padding(
  //                                                 padding: EdgeInsets.only(
  //                                                   right: 2,
  //                                                 ),
  //                                                 child: Icon(
  //                                                   Icons.star,
  //                                                   size: 13,
  //                                                   color: Color(0xffF59E0B),
  //                                                 ),
  //                                               ),
  //                                             ),
  //
  //                                             const Icon(
  //                                               Icons.star,
  //                                               size: 13,
  //                                               color: Color(0xffD1D5DB),
  //                                             ),
  //
  //                                             const SizedBox(width: 4),
  //
  //                                             Text(
  //                                               r.rating,
  //                                               style: GoogleFonts.poppins(
  //                                                 fontSize: 11,
  //                                                 fontWeight: FontWeight.w500,
  //                                                 color: const Color(
  //                                                   0xffACACAC,
  //                                                 ),
  //                                               ),
  //                                             ),
  //                                           ],
  //                                         ),
  //                                       ],
  //                                     ),
  //                                   ),
  //                                 ],
  //                               ),
  //
  //                               const SizedBox(height: 18),
  //
  //                               /// COMMENT
  //                               Text(
  //                                 r.comment,
  //                                 maxLines: 3,
  //                                 overflow: TextOverflow.ellipsis,
  //                                 style: GoogleFonts.poppins(
  //                                   fontSize: 11,
  //                                   height: 1.5,
  //                                   fontWeight: FontWeight.w500,
  //                                   color: AppColor.textColor,
  //                                 ),
  //                               ),
  //
  //                               // const Spacer(),
  //                               SizedBox(height: 5),
  //
  //                               /// TIME
  //                               Text(
  //                                 '2 weeks ago',
  //                                 style: GoogleFonts.poppins(
  //                                   fontSize: 11,
  //                                   fontWeight: FontWeight.w500,
  //                                   color: const Color(0xffACACAC),
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                         const SizedBox(height: 20),
  //                       ],
  //                     ),
  //                   );
  //                 }),
  //               ),
  //             ],
  //           ),
  //         ),
  //
  //         /* Row(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             /// LEFT RATING BOX
  //             Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Row(
  //                   children: [
  //                     const Icon(
  //                       Icons.star,
  //                       color: Color(0xffF59E0B),
  //                       size: 15,
  //                     ),
  //                     const SizedBox(width: 6),
  //                     Text(
  //                       '4.9',
  //                       style: GoogleFonts.poppins(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.w500,
  //                         color: const Color(0xff111827),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //
  //                 const SizedBox(height: 6),
  //
  //                 Text(
  //                   'Out of 5',
  //                   style: GoogleFonts.poppins(
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.w500,
  //                     color: const Color(0xff111827),
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 10),
  //
  //                 Row(
  //                   children: List.generate(
  //                     5,
  //                         (index) => Padding(
  //                       padding: const EdgeInsets.only(right: 2),
  //                       child: Icon(
  //                         Icons.star,
  //                         size: 20,
  //                         color: index < 4
  //                             ? const Color(0xffF59E0B)
  //                             : const Color(0xffD1D5DB),
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 8),
  //
  //                 Text(
  //                   'Based on 18 reviews',
  //                   style: GoogleFonts.poppins(
  //                     fontSize: 10,
  //                     fontWeight: FontWeight.w500,
  //                     color: AppColor.textColor,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //
  //             const SizedBox(width: 18),
  //
  //             /// REVIEW CARDS
  //             Expanded(
  //               child: SizedBox(
  //                 height: 215,
  //                 child: ListView.separated(
  //                   scrollDirection: Axis.horizontal,
  //                   itemCount: c.reviews.length,
  //                   separatorBuilder: (_, __) =>
  //                   const SizedBox(width: 14),
  //                   itemBuilder: (context, index) {
  //                     final r = c.reviews[index];
  //
  //                     return Container(
  //                       width: 220,
  //                       padding: const EdgeInsets.all(14),
  //                       decoration: BoxDecoration(
  //                         borderRadius: BorderRadius.circular(14),
  //                         border: Border.all(
  //                           color: const Color(0xffE5E7EB),
  //                         ),
  //                         color: Colors.white,
  //                       ),
  //                       child: Column(
  //                         crossAxisAlignment:
  //                         CrossAxisAlignment.start,
  //                         children: [
  //                           /// USER INFO
  //                           Row(
  //                             crossAxisAlignment:
  //                             CrossAxisAlignment.start,
  //                             children: [
  //                               CircleAvatar(
  //                                 radius: 22,
  //                                 backgroundImage:
  //                                 r.avatarAsset != null
  //                                     ? AssetImage(
  //                                   r.avatarAsset!,
  //                                 )
  //                                     : null,
  //                               ),
  //
  //                               const SizedBox(width: 10),
  //
  //                               Expanded(
  //                                 child: Column(
  //                                   crossAxisAlignment:
  //                                   CrossAxisAlignment.start,
  //                                   children: [
  //                                     Text(
  //                                       r.name,
  //                                       style:
  //                                       GoogleFonts.poppins(
  //                                         fontSize: 16,
  //                                         fontWeight:
  //                                         FontWeight.w600,
  //                                         color:
  //                                         const Color(
  //                                           0xff111827,
  //                                         ),
  //                                       ),
  //                                     ),
  //
  //                                     const SizedBox(height: 2),
  //
  //                                     Row(
  //                                       children: [
  //                                         ...List.generate(
  //                                           4,
  //                                               (index) => const Padding(
  //                                             padding:
  //                                             EdgeInsets.only(
  //                                                 right: 2),
  //                                             child: Icon(
  //                                               Icons.star,
  //                                               size: 16,
  //                                               color: Color(
  //                                                   0xffF59E0B),
  //                                             ),
  //                                           ),
  //                                         ),
  //
  //                                         const Icon(
  //                                           Icons.star,
  //                                           size: 16,
  //                                           color: Color(
  //                                               0xffD1D5DB),
  //                                         ),
  //
  //                                         const SizedBox(width: 4),
  //
  //                                         Text(
  //                                           r.rating,
  //                                           style:
  //                                           GoogleFonts
  //                                               .poppins(
  //                                             fontSize: 14,
  //                                             fontWeight:
  //                                             FontWeight.w500,
  //                                             color:
  //                                             const Color(
  //                                               0xff9CA3AF,
  //                                             ),
  //                                           ),
  //                                         ),
  //                                       ],
  //                                     ),
  //                                   ],
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //
  //                           const SizedBox(height: 18),
  //
  //                           /// COMMENT
  //                           Text(
  //                             r.comment,
  //                             maxLines: 3,
  //                             overflow:
  //                             TextOverflow.ellipsis,
  //                             style: GoogleFonts.poppins(
  //                               fontSize: 15,
  //                               height: 1.5,
  //                               fontWeight: FontWeight.w500,
  //                               color: const Color(0xff111827),
  //                             ),
  //                           ),
  //
  //                           const Spacer(),
  //
  //                           /// TIME
  //                           Text(
  //                             '2 weeks ago',
  //                             style: GoogleFonts.poppins(
  //                               fontSize: 14,
  //                               fontWeight: FontWeight.w500,
  //                               color: const Color(0xff9CA3AF),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     );
  //                   },
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),*/
  //       ],
  //     ),
  //   );
  // }

  Widget _reviewsSection(TenantPropertyDetailController c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(5, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Obx(
            () => Row(
              children: [
                Text(
                  'Reviews (${c.reviewsCount.value})',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
                const Spacer(),
                // if (c.reviewsCount.value > 0)
                //   GestureDetector(
                //     onTap: () {
                //       // View all navigate
                //     },
                //     child: Text(
                //       'View all',
                //       style: GoogleFonts.poppins(
                //         fontSize: 11,
                //         fontWeight: FontWeight.w500,
                //         color: AppColor.primaryColor,
                //       ),
                //     ),
                //   ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Obx(() {
            if (c.isLoading.value) {
              return SizedBox(
                height: 100,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColor.primaryColor,
                  ),
                ),
              );
            }

            if (c.reviewList.isEmpty) {
              return Center(
                child: Text(
                  'No reviews yet',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColor.textColor,
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rating summary row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left — avg rating box
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SvgPicture.asset(
                              ProjectImages.ratingStar,
                              width: 15,
                              height: 15,
                            ),
                            const SizedBox(width: 6),
                            Obx(
                              () => Text(
                                double.tryParse(
                                      c.averageRating.value,
                                    )?.toStringAsFixed(1) ??
                                    '0.0',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColor.textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Out of 5',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Obx(() {
                          final avg =
                              double.tryParse(c.averageRating.value) ?? 0;
                          return Row(
                            children: List.generate(5, (index) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 2),
                                child: SvgPicture.asset(
                                  ProjectImages.ratingStar,
                                  width: 12,
                                  height: 12,
                                  color: index < avg.round()
                                      ? const Color(0xffF59E0B)
                                      : const Color(0xffD3D3D3),
                                ),
                              );
                            }),
                          );
                        }),
                        const SizedBox(height: 8),
                        Obx(
                          () => Text(
                            'Based on ${c.reviewsCount.value} reviews',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColor.textColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 18),

                    // Right — horizontal review cards
                    Expanded(
                      child: SizedBox(
                        height: 175,
                        child: Obx(
                          () => ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount:
                                c.reviewList.length +
                                (c.hasNextPage.value ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, index) {
                              // Load more card
                              if (index == c.reviewList.length) {
                                return GestureDetector(
                                  onTap: () => c.loadMoreReviews(),
                                  child: Container(
                                    width: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColor.primaryColor,
                                      ),
                                    ),
                                    child: Obx(
                                      () => c.isLoadingMore.value
                                          ? Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColor.primaryColor,
                                              ),
                                            )
                                          : Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.arrow_forward_ios,
                                                  color: AppColor.primaryColor,
                                                  size: 16,
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  'More',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color:
                                                        AppColor.primaryColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                );
                              }

                              final r = c.reviewList[index];
                              return _reviewCard(r);
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _reviewCard(GetListingReviewItems r) {
    final rating = double.tryParse(r.rating ?? '0') ?? 0;

    return Container(
      width: 170,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(5, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColor.primaryColor.withOpacity(0.1),
                backgroundImage: r.user?.profilePicUrl != null
                    ? NetworkImage(
                        AppConstant.imageUrl + r.user!.profilePicUrl!,
                      )
                    : null,
                child: r.user?.profilePicUrl == null
                    ? Text(
                        (r.user?.name ?? 'U')[0].toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColor.primaryColor,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.user?.name ?? 'Anonymous',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Row(
                          children: List.generate(5, (i) {
                            return Icon(
                              i < rating.round()
                                  ? Icons.star
                                  : Icons.star_border,
                              size: 12,
                              color: i < rating.round()
                                  ? const Color(0xffF59E0B)
                                  : const Color(0xffD1D5DB),
                            );
                          }),
                        ),
                        SizedBox(width: 5),
                        Text(
                          (double.tryParse(r.rating?.toString() ?? '0') ?? 0.0)
                              .toStringAsFixed(1),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xffACACAC),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Comment
          Expanded(
            child: Text(
              r.comment ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: AppColor.textColor,
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Time
          Text(
            _timeAgo(r.createdAt),
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: const Color(0xffACACAC),
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(date);
      if (diff.inDays >= 30) return '${(diff.inDays / 30).floor()} months ago';
      if (diff.inDays >= 7) return '${(diff.inDays / 7).floor()} weeks ago';
      if (diff.inDays > 0) return '${diff.inDays} days ago';
      if (diff.inHours > 0) return '${diff.inHours} hours ago';
      return 'Just now';
    } catch (_) {
      return '';
    }
  }

  /*Widget _reviewsSection(TenantPropertyDetailController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Reviews',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              'View all',
              style: GoogleFonts.poppins(
                color: AppColor.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...c.reviews.map(
          (r) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffE5E7EB)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: r.avatarAsset != null
                      ? AssetImage(r.avatarAsset!)
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            r.name,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            r.rating,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        r.comment,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xff6B7280),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }*/

  /* Widget _availabilityFields(TenantPropertyDetailController c) {
    return Column(
      children: [
        Obx(
          () => InkWell(
            onTap: () => c.showAvailabilityCalendar.toggle(),
            child: _fieldRow(
              'Available From',
              c.availableFromLabel.value,
              Icons.calendar_today_outlined,
            ),
          ),
        ),
        Obx(() {
          if (!c.showAvailabilityCalendar.value) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TenantDesignCalendar(
              focusedMonth: c.calendarMonth.value,
              selectedDate: c.selectedAvailableDate.value,
              onDaySelected: c.selectAvailableDate,
              onMonthChanged: (m) => c.calendarMonth.value = m,
            ),
          );
        }),
        const SizedBox(height: 12),
        Obx(
          () => _dropdownField('Minimum Stay', c.minimumStay.value, [
            '1 Month',
            '3 Month',
            '6 Month',
            '12 Month',
          ], (v) => c.minimumStay.value = v!),
        ),
        const SizedBox(height: 12),
        Obx(
          () => _dropdownField('Lease Type', c.leaseType.value, [
            'Monthly',
            'Weekly',
            'Daily',
          ], (v) => c.leaseType.value = v!),
        ),
      ],
    );
  }

  Widget _fieldRow(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        // border: Border.all(color: const Color(0xffE5E7EB)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: const Color(0xff9CA3AF),
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: AppColor.primaryColor, size: 20),
        ],
      ),
    );
  }

  Widget _dropdownField(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffE5E7EB)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(labelText: label, border: InputBorder.none),
        items: items
            .map((i) => DropdownMenuItem(value: i, child: Text(i)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }*/
  Widget _availabilityFields(TenantPropertyDetailController c) {
    return Column(
      children: [
        /// AVAILABLE FROM
        // Obx(
        //   () => InkWell(
        //     onTap: () => c.showAvailabilityCalendar.toggle(),
        //     child: _availabilityRow(
        //       title: 'Available From',
        //       subtitle: 'Earliest move-in date',
        //       value: c.availableFromLabel.value,
        //       icon: Icons.calendar_month,
        //       isDropdown: false,
        //     ),
        //   ),
        // ),
        //
        // Obx(() {
        //   if (!c.showAvailabilityCalendar.value) {
        //     return const SizedBox.shrink();
        //   }
        //
        //   return Padding(
        //     padding: const EdgeInsets.only(top: 12),
        //     child: TenantDesignCalendar(
        //       focusedMonth: c.calendarMonth.value,
        //       selectedDate: c.selectedAvailableDate.value,
        //       onDaySelected: c.selectAvailableDate,
        //       onMonthChanged: (m) => c.calendarMonth.value = m,
        //     ),
        //   );
        // }),
        Obx(
          () => _availabilityDropdownRow(
            title: 'Available From',
            subtitle: 'Earliest move-in date',
            icon: Icons.calendar_month,
            value: c.minimumStay.value,
            name: formatValidity(
              c.listingDetail.value!.availableFrom.toString(),
            ),
            items: const ['1 Month', '3 Month', '6 Month', '12 Month'],
            onChanged: (v) => c.minimumStay.value = v!,
          ),
        ),
        const SizedBox(height: 18),

        /// MINIMUM STAY
        Obx(
          () => _availabilityDropdownRow(
            title: 'Minimum Stay',
            subtitle: 'Minimum duration to book',
            icon: Icons.access_time_filled,
            value: c.minimumStay.value,
            name: c.listingDetail.value!.stayType == 'long_stay'
                ? "Long Stay"
                : 'Short Stay',
            items: const ['1 Month', '3 Month', '6 Month', '12 Month'],
            onChanged: (v) => c.minimumStay.value = v!,
          ),
        ),

        const SizedBox(height: 18),

        /// LEASE TYPE
        Obx(
          () => _availabilityDropdownRow(
            name: formatRentUnit(
              c.listingDetail.value!.rentPriceUnit.toString(),
            ),
            title: 'Lease Type',
            subtitle: 'Choose your preferred lease type',
            icon: Icons.description,
            value: c.leaseType.value,
            items: const ['Monthly', 'Weekly', 'Daily'],
            onChanged: (v) => c.leaseType.value = v!,
          ),
        ),
      ],
    );
  }

  String formatValidity(String? date) {
    if (date == null || date.isEmpty) return '';

    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('d MMMM yyyy').format(parsedDate);
    } catch (e) {
      return '';
    }
  }

  String formatRentUnit(String? unit) {
    if (unit == null || unit.isEmpty) return 'Month';

    return unit
        .replaceFirst('per_', '')
        .split('_')
        .map((e) => e[0].toUpperCase() + e.substring(1).toLowerCase())
        .join(' ');
  }

  /// COMMON ROW DESIGN
  Widget _availabilityRow({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
    bool isDropdown = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// LEFT SIDE
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 2),
                child: SvgPicture.asset(ProjectImages.shortDay),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 16),

        /// RIGHT BOX
        Container(
          height: 44,
          constraints: const BoxConstraints(minWidth: 140),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColor.blackColor.withOpacity(0.1),
                blurRadius: 4,
                offset: Offset(5, 3),
              ),
            ],
          ),
          // decoration: BoxDecoration(
          //   color: Colors.white,
          //   borderRadius: BorderRadius.circular(10),
          //   // border: Border.all(
          //   //   color: const Color(0xffECECEC),
          //   // ),
          //
          // ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textColor,
                ),
              ),

              const SizedBox(width: 12),
              SvgPicture.asset(ProjectImages.shortDay),
              // Icon(
              //   isDropdown
              //       ? Icons.keyboard_arrow_down
              //       : Icons.calendar_today,
              //   size: 18,
              //   color: AppColor.textColor,
              // ),
            ],
          ),
        ),
      ],
    );
  }

  /// DROPDOWN ROW
  Widget _availabilityDropdownRow({
    required String title,
    required String subtitle,
    required String name,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// LEFT SIDE
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 2),
                child: Icon(icon, color: Colors.black, size: 26),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 16),

        /// DROPDOWN
        Container(
          height: 48,
          width: 140,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColor.blackColor.withOpacity(0.1),
                blurRadius: 4,
                offset: Offset(5, 3),
              ),
            ],
          ),
          child: Center(
            child: Text(
              name,
              style: GoogleFonts.poppins(
                color: AppColor.textColor,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
        // Container(
        //   height: 48,
        //   width: 140,
        //   padding: const EdgeInsets.symmetric(horizontal: 12),
        //   decoration: BoxDecoration(
        //     color: AppColor.whiteColor,
        //     borderRadius: BorderRadius.circular(10),
        //     boxShadow: [
        //       BoxShadow(
        //         color: AppColor.blackColor.withOpacity(0.1),
        //         blurRadius: 4,
        //         offset: Offset(5, 3),
        //       ),
        //     ],
        //   ),
        //   child: DropdownButtonHideUnderline(
        //     child: DropdownButton<String>(
        //       value: value,
        //       isExpanded: true,
        //       icon: const Icon(
        //         Icons.keyboard_arrow_down,
        //         color: Color(0xff111827),
        //       ),
        //       style: GoogleFonts.poppins(
        //         fontSize: 13,
        //         fontWeight: FontWeight.w500,
        //         color: AppColor.textColor,
        //       ),
        //       items: items
        //           .map((e) => DropdownMenuItem(
        //
        //
        //           value: e, child: Text(e)))
        //           .toList(),
        //       onChanged: onChanged,
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _bottomBar(TenantPropertyDetailController c) {
    // final item = c.listingDetail.value;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(() {
            final item = c.listingDetail.value;
            final isSale = item?.purpose == 'sale';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isSale
                      ? '${item?.currency ?? 'XAF'} ${ListingUtils.formatPriceNumber(item?.salePrice)}'
                      : 'XAF ${double.tryParse(item?.rentPrice ?? "0")?.toInt() ?? 0}',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColor.blackColor,
                  ),
                ),
                Text(
                  isSale
                      ? ListingUtils.formatSaleStatus(item?.saleStatus)
                      : ((item?.rentPriceUnit ?? 'Month')
                              .replaceAll('per_', '')
                              .capitalizeFirst ??
                          'Month'),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColor.textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(width: 16),
          Obx(() {
            final isSale = c.listingDetail.value?.purpose == 'sale';
            return SizedBox(
              width: isSale ? 175 : 150,
              child: Material(
                color: AppColor.primaryColor,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () {
                    if (isSale) {
                      c.openChatWithSeller();
                      return;
                    }
                    final imagePath =
                        c.imageUrls.isNotEmpty ? c.imageUrls[0] : '';

                    final imageUrl = imagePath.startsWith('http')
                        ? imagePath
                        : '${AppConstant.imageUrl}$imagePath';
                    c.onReserve(
                      c.listingDetail.value!.title.toString(),
                      c.listingDetail.value!.address1.toString(),
                      c.listingDetail.value!.rentPrice.toString(),
                      c.listingDetail.value!.securityDeposit.toString(),
                      c.listingDetail.value!.roomDetails.toString(),
                      c.listingDetail.value!.bathrooms.toString(),
                      c.listingDetail.value!.propertyArea.toString(),
                      c.listingDetail.value!.furnishingStatus
                          .toString()
                          .capitalizeFirst
                          .toString(),
                      formatValidity(
                        c.listingDetail.value!.availableFrom.toString(),
                      ),
                      c.listingDetail.value!.stayType == 'long_stay'
                          ? "Long Stay"
                          : 'Short Stay',
                      formatRentUnit(
                        c.listingDetail.value!.rentPriceUnit.toString(),
                      ),
                      imageUrl,
                      c.listingDetail.value!.listingId.toString(),
                      ownerId: c.listingDetail.value!.owner?.id,
                      ownerName: c.listingDetail.value!.owner?.name,
                      ownerAvatar: c.listingDetail.value!.owner?.profilePicUrl,
                      enquiryId: c.listingDetail.value!.enquiryId,
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      isSale ? 'CHAT WITH SELLER' : 'Reserve',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: isSale ? 13 : 15,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _saleSpecsSection(
    BuildContext context,
    TenantListingDetailDataModel item,
  ) {
    final rows = <MapEntry<String, String>>[
      if ((item.landUseType ?? '').isNotEmpty)
        MapEntry('Land Use', item.landUseType!),
      if ((item.roadAccess ?? '').isNotEmpty)
        MapEntry('Road Access', item.roadAccess!),
      if (item.utilities != null && item.utilities!.isNotEmpty)
        MapEntry('Utilities', item.utilities!.join(', ')),
      if ((item.titleSurveyInfo ?? '').isNotEmpty)
        MapEntry('Title / Survey Info', item.titleSurveyInfo!),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(5, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Property & Land Specifications',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColor.textColor,
            ),
          ),
          const SizedBox(height: 10),
          ...rows.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 125,
                    child: Text(
                      e.key,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xff6B7280),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      e.value,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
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

  void _showReportDialog(
    BuildContext context,
    TenantPropertyDetailController c,
  ) {
    final reasonCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Report Listing',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColor.textColor,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonCtrl,
              maxLength: 255,
              style: GoogleFonts.poppins(fontSize: 12),
              decoration: InputDecoration(
                labelText: 'Reason *',
                hintText: 'e.g. Incorrect price or suspicious listing',
                labelStyle: GoogleFonts.poppins(fontSize: 12),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: detailsCtrl,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 12),
              decoration: InputDecoration(
                labelText: 'Additional Details (optional)',
                labelStyle: GoogleFonts.poppins(fontSize: 12),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryColor,
            ),
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) {
                Get.snackbar('Required', 'Please enter a reason',
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              final ok = await c.reportSaleListing(
                reasonCtrl.text,
                detailsCtrl.text,
              );
              if (ok && ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(
              'Submit',
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
