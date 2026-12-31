import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_review_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_app_bar.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_form_styles.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../utils/app_constant.dart';

class AddListingReviewScreen extends StatefulWidget {
  AddListingReviewScreen({super.key});

  @override
  State<AddListingReviewScreen> createState() => _AddListingReviewScreenState();
}

class _AddListingReviewScreenState extends State<AddListingReviewScreen> {
  late final AddListingReviewController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AddListingReviewController>()
        ? Get.find<AddListingReviewController>()
        : Get.put(AddListingReviewController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: addListingAppBar('Review & Submit'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Review & Submit', style: addListingHeadingStyle()),
                    const SizedBox(height: 6),
                    Text(
                      'Please review all details carefully before submitting your listings.',
                      style: addListingSubheadingStyle(),
                    ),
                    const SizedBox(height: 20),
                    _reviewCard(
                      icon: ProjectImages.basicInfo,
                      title: 'Basic Information',
                      onEdit: controller.editBasic,
                      child: _basicContent(controller),
                    ),
                    const SizedBox(height: 12),
                    _reviewCard(
                      icon: ProjectImages.editLocation,
                      title: 'Location',
                      onEdit: controller.editLocation,
                      child: _locationContent(controller),
                    ),
                    const SizedBox(height: 12),
                    _reviewCard(
                      icon: ProjectImages.propertyDetails,
                      title: 'Property Details',
                      onEdit: controller.editDetails,
                      child: _detailsContent(controller),
                    ),
                    const SizedBox(height: 12),
                    _reviewCard(
                      icon: ProjectImages.photos,
                      title: 'Photos',
                      onEdit: controller.editPhotos,
                      child: _photosContent(controller),
                    ),
                    const SizedBox(height: 16),
                    _whatHappensNextBox(),
                  ],
                ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Obx(
              () => controller.isSubmitting.value
                  ?  Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,))
                  : CommonButton(
                      title: 'Submit Listing',
                      onTap: controller.submitListing,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewCard({
    required String icon,
    required String title,
    required VoidCallback onEdit,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(icon,width: 18,height: 18,),
              // Icon(icon, color: AppColor.primaryColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: GoogleFonts.poppins(
                  color: AppColor.blackColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                )),
              ),
              InkWell(
                onTap: onEdit,
                child: Container(
                  height: 25,width: 50,
                  decoration: BoxDecoration(
                    color: Color(0xffEEF4FE),
                    borderRadius: BorderRadius.circular(3)
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(ProjectImages.edit,width: 11,height: 11,),
                      // Icon(Icons.edit_outlined, size: 16, color: AppColor.primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        'Edit',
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
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: addListingSubheadingStyle()),
          ),
          Expanded(
            child: Text(
              value,
              style: addListingSubheadingStyle().copyWith(
                color: AppColor.textColor,
                fontWeight: FontWeight.w500,
                fontSize: 12
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _basicContent(AddListingReviewController c) {
    return Obx(
      () => Column(
        children: [
          _infoRow('Purpose', c.basic.isSale ? 'For Sale' : 'For Rent'),
          if (c.basic.isSale) _infoRow('Seller Role', c.sellerTypeDisplay),
          _infoRow('Property Type', c.propertyTypeLabel),
          _infoRow('Listing Type', c.listingTypeLabel),
          _infoRow('Title', c.propertyTitle),
          if (!c.basic.isSale) _infoRow('Stay Type', c.getSelectedStayType),
          _infoRow('Description', c.description),
        ],
      ),
    );
  }
  Widget _locationContent(AddListingReviewController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Address
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Address",
              style: addListingSubheadingStyle().copyWith(
                color: AppColor.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                c.fullAddress,
                maxLines: 3,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: addListingSubheadingStyle().copyWith(
                  color: AppColor.textColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        /// Map
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Map Location",
              style: addListingSubheadingStyle().copyWith(
                color: AppColor.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 100,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: c.location.mapPosition.value,
                      initialZoom: 14,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName:
                        'com.stayprime.stay_prime',
                      ),

                      MarkerLayer(
                        markers: [
                          Marker(
                            point: c.location.mapPosition.value,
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
            ),
          ],
        ),
      ],
    );
  }
  // Widget _locationContent(AddListingReviewController c) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       // Row(
  //       //   crossAxisAlignment: CrossAxisAlignment.start,
  //       // mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       //   children: [
  //       //     Text(
  //       //       "Address",
  //       //       style: addListingSubheadingStyle().copyWith(
  //       //         color: AppColor.textColor,
  //       //         fontWeight: FontWeight.w500,
  //       //       ),
  //       //     ),
  //       //     SizedBox(width: 25,),
  //       //     Expanded(
  //       //       child: Text(
  //       //         c.fullAddress,
  //       //         maxLines: 3,
  //       //         style: addListingSubheadingStyle().copyWith(
  //       //           color: AppColor.textColor,
  //       //           fontWeight: FontWeight.w500,
  //       //         fontSize: 10
  //       //         // height: 3
  //       //         ),
  //       //       ),
  //       //     ),
  //       //   ],
  //       // ),
  //       Row(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(
  //             "Address",
  //             style: addListingSubheadingStyle().copyWith(
  //               color: AppColor.textColor,
  //               fontWeight: FontWeight.w500,
  //             ),
  //           ),
  //
  //           Flexible(
  //             child: Text(
  //               c.fullAddress,
  //               maxLines: 3,
  //               textAlign: TextAlign.end,
  //               overflow: TextOverflow.ellipsis,
  //               style: addListingSubheadingStyle().copyWith(
  //                 color: AppColor.textColor,
  //                 fontWeight: FontWeight.w500,
  //                 fontSize: 10,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 10),
  //       Row(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             "Map Location",
  //             style: addListingSubheadingStyle().copyWith(
  //               color: AppColor.textColor,
  //               fontWeight: FontWeight.w500,
  //             ),
  //           ),
  //
  //           const SizedBox(width: 12),
  //
  //           Expanded(
  //             child: ClipRRect(
  //               borderRadius: BorderRadius.circular(8),
  //               child: SizedBox(
  //                 height: 100,
  //                 child: FlutterMap(
  //                   options: MapOptions(
  //                     initialCenter: c.location.mapPosition.value,
  //                     initialZoom: 14,
  //                     interactionOptions: const InteractionOptions(
  //                       flags: InteractiveFlag.none,
  //                     ),
  //                   ),
  //                   children: [
  //                     TileLayer(
  //                       urlTemplate:
  //                       'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  //                       userAgentPackageName:
  //                       'com.stayprime.stay_prime',
  //                     ),
  //
  //                     MarkerLayer(
  //                       markers: [
  //                         Marker(
  //                           point: c.location.mapPosition.value,
  //                           width: 32,
  //                           height: 32,
  //                           child: Icon(
  //                             Icons.location_on,
  //                             color: AppColor.primaryColor,
  //                             size: 32,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       )
  //       // ClipRRect(
  //       //   borderRadius: BorderRadius.circular(8),
  //       //   child: SizedBox(
  //       //     height: 100,
  //       //     child: FlutterMap(
  //       //       options: MapOptions(
  //       //         initialCenter: c.location.mapPosition.value,
  //       //         initialZoom: 14,
  //       //         interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
  //       //       ),
  //       //
  //       //       children: [
  //       //         TileLayer(
  //       //           urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  //       //           userAgentPackageName: 'com.stayprime.stay_prime',
  //       //         ),
  //       //         MarkerLayer(
  //       //           markers: [
  //       //             Marker(
  //       //               point: c.location.mapPosition.value,
  //       //               width: 32,
  //       //               height: 32,
  //       //               child: Icon(Icons.location_on, color: AppColor.primaryColor, size: 32),
  //       //             ),
  //       //           ],
  //       //         ),
  //       //       ],
  //       //     ),
  //       //   ),
  //       // ),
  //     ],
  //   );
  // }

  Widget _detailsContent(AddListingReviewController c) {
    final amenities = c.selectedAmenities;
    final visible = amenities.take(4).toList();
    final extra = c.extraAmenityCount;

    return Column(
      children: [
        // _infoRow('Property Type', c.details.layoutLabel(c.details.layout.value)),
        _infoRow('Rooms', c.details.selectedBedroom.value),
        _infoRow('Bathrooms', c.details.selectedBathroom.value),
        if (!c.basic.isSale) _infoRow('Furnishing\nStatus', c.furnishingLabel),
        _infoRow('Area', '${c.details.areaController.text} ${c.details.areaUnit.value}'),
        if (c.basic.isSale) ...[
          _infoRow('Sale Price', c.salePriceDisplay),
          if (c.details.landUseType.value.isNotEmpty)
            _infoRow('Land Use', c.details.landUseType.value.replaceAll('_', ' ')),
          if (c.details.roadAccess.value.isNotEmpty)
            _infoRow('Road Access', c.details.roadAccess.value),
          if (c.details.selectedUtilities.isNotEmpty)
            _infoRow('Utilities', c.details.selectedUtilities.join(', ')),
          if (c.details.titleSurveyController.text.trim().isNotEmpty)
            _infoRow('Title/Survey', c.details.titleSurveyController.text.trim()),
          if (c.details.videoUrlController.text.trim().isNotEmpty)
            _infoRow('Video Tour', c.details.videoUrlController.text.trim()),
          if (c.photos.authorityDocumentName.value != null ||
              c.photos.existingAuthorityDocumentName.value != null)
            _infoRow(
              'Authority Doc',
              c.photos.authorityDocumentName.value ??
                  c.photos.existingAuthorityDocumentName.value!,
            ),
        ] else ...[
          _infoRow('Rent Price', c.rentDisplay),
          _infoRow('Security Deposit', c.depositDisplay),
          _infoRow('Available From', c.details.formattedAvailableDate),
        ],
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                'Amenities',
                style: addListingSubheadingStyle(),
              ),
            ),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...visible.map(
                        (a) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.network(
                            a.iconUrl.toString(),
                            width: 16,color: AppColor.primaryColor,
                            height: 16,
                            errorBuilder: (context, error, stackTrace) {
                              return  SizedBox(
                                width: 22,
                                height: 22,
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 18,
                                  color: AppColor.primaryColor,
                                ),
                              );
                            },
                            placeholderBuilder: (_) => SizedBox(
                              width: 22, height: 22,
                              child: Icon(Icons.image_not_supported,
                                color: AppColor.primaryColor,),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Text(
                          //   a.name, // amenity name
                          //   style: GoogleFonts.poppins(
                          //     fontSize: 12,
                          //     fontWeight: FontWeight.w500,
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                  if (extra > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffF3F4F6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '+$extra More',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        )
        // Row(
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   children: [
        //     SizedBox(width: 110, child: Text('Amenities', style: addListingSubheadingStyle())),
        //     Expanded(
        //       child: Wrap(
        //         spacing: 8,
        //         runSpacing: 8,
        //         children: [
        //           ...visible.map(
        //             (a) => SvgPicture.asset(a.iconPath, width: 18, height: 18),
        //           ),
        //           if (extra > 0)
        //             Container(
        //               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        //               // decoration: BoxDecoration(
        //               //   color: const Color(0xffF3F4F6),
        //               //   borderRadius: BorderRadius.circular(12),
        //               // ),
        //               child: Text(
        //                 '+$extra More',
        //                 style: GoogleFonts.poppins(
        //                   fontSize: 10,
        //                   fontWeight: FontWeight.w600,
        //                   color: AppColor.textColor,
        //                 ),
        //               ),
        //             ),
        //         ],
        //       ),
        //     ),
        //   ],
        // ),
      ],
    );
  }
  Widget _photosContent(AddListingReviewController c) {
    final paths = c.photos.allPhotoPaths;
    final show = paths.take(4).toList();
    final extra = paths.length > 4 ? paths.length - 4 : 0;

    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: show.length + (extra > 0 ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          if (index < show.length) {
            final imagePath = show[index];

            print('show[index] == $imagePath');

            final isNetworkImage = imagePath.startsWith('https') || imagePath.startsWith('/https');
            // final isNetworkImage = imagePath.startsWith('/uploads') || imagePath.startsWith('/uploads');

            return ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: isNetworkImage
                  ? Image.network(
                   imagePath,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _imagePlaceholder();
                },
              )
                  : Image.file(
                File(imagePath),
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _imagePlaceholder();
                },
              ),
            );
          }

          return Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xffEEF4FE),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  '+$extra',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColor.primaryColor,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(7),
      ),
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 20,
      ),
    );
  }
  // Widget _photosContent(AddListingReviewController c) {
  //   final paths = c.photos.allPhotoPaths;
  //   final show = paths.take(4).toList();
  //   final extra = paths.length > 4 ? paths.length - 4 : 0;
  //
  //   return SizedBox(
  //     height: 56,
  //     child: ListView.separated(
  //       scrollDirection: Axis.horizontal,
  //       itemCount: show.length + (extra > 0 ? 1 : 0),
  //       separatorBuilder: (_, __) => const SizedBox(width: 8),
  //       itemBuilder: (_, index) {
  //         if (index < show.length) {
  //           print('show[index]==${show[index]}');
  //           return ClipRRect(
  //             borderRadius: BorderRadius.circular(7),
  //             child:
  //             Image.network(
  //               show[index],
  //               width: 56,
  //               height: 56,
  //               fit: BoxFit.cover,
  //             ),
  //           )
  //             /*Image.file(
  //               File(show[index]),
  //               width: 56,
  //               height: 56,
  //               fit: BoxFit.cover,
  //             ),
  //           )*/;
  //         }
  //         return Container(
  //           width: 56,
  //           height: 56,
  //           alignment: Alignment.center,
  //           decoration: BoxDecoration(
  //             color: const Color(0xffEEF4FE),
  //             borderRadius: BorderRadius.circular(7),
  //           ),
  //           child: Center(
  //             child: Padding(
  //               padding: const EdgeInsets.only(right: 10),
  //               child: Text(
  //                 textAlign: TextAlign.center,
  //                 '+$extra',
  //                 style: GoogleFonts.poppins(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w500,
  //                   color: AppColor.primaryColor,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }

  Widget _whatHappensNextBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF3F6FE),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(ProjectImages.happenNext,width: 18,height: 18,),
          // Icon(Icons.verified_user_outlined, color: AppColor.primaryColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What happens next?',
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your listing will be reviewed by our team. You will be notified once it is approved and live.',
                  style: addListingSubheadingStyle().copyWith(color: AppColor.blackColor,fontSize: 10,fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
