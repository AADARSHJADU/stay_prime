import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_photos_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_app_bar.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_form_styles.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';
class AddListingPhotosScreen extends StatefulWidget {
  AddListingPhotosScreen({super.key});

  @override
  State<AddListingPhotosScreen> createState() => _AddListingPhotosScreenState();
}

class _AddListingPhotosScreenState extends State<AddListingPhotosScreen> {
  late final AddListingPhotosController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AddListingPhotosController>()
        ? Get.find<AddListingPhotosController>()
        : Get.put(AddListingPhotosController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: addListingAppBar('Property Photos'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Property Photos', style: addListingHeadingStyle()),
                  const SizedBox(height: 6),
                  Text(
                    'Add clear and attractive photos of your property. You can add upto 20 Photos.',
                    style: addListingSubheadingStyle(),
                  ),
                  const SizedBox(height: 20),
                  Text('Main Photo', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 10),
                  Obx(() => _mainPhotoSection(controller)),
                  const SizedBox(height: 20),
                  Obx(
                    () => Text(
                      'Additional Photos (${controller.additionalCount}/${AddListingPhotosController.maxPhotos})',
                      style: addListingSectionTitleStyle(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(() => _additionalGrid(controller)),
                  Obx(() {
                    if (!controller.isSale) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _authorityDocumentSection(controller),
                      ],
                    );
                  }),
                  const SizedBox(height: 16),
                  _photoTipsBox(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: CommonButton(title: 'Next', onTap: controller.onNext),
          ),
        ],
      ),
    );
  }

  Widget _mainPhotoSection(AddListingPhotosController c) {
    return
      SizedBox(
        height: 150,
        child: Row(
          children: [
            Row(
              children: [
                _dottedUploadBox(
                  icon: ProjectImages.addPhotos,
                  title: c.hasMainPhoto
                      ? 'Replace Photo'
                      : 'Add Main Photo',
                  subtitle: 'JPG, PNG or WEBP, Max size 5 MB',
                  onTap: c.hasMainPhoto
                      ? c.replaceMainPhoto
                      : c.pickMainPhoto, c : c,
                ),
              ],
            ),
          ],
        ),
      );

    /* SizedBox(
      height: 140,
      child: Row(
        children: [
          // if (c.hasMainPhoto)
          //   Expanded(
          //     flex: 3,
          //     child: _photoPreview(
          //       path: c.mainPhotoPath.value!,
          //       showMainBadge: true,
          //       onRemove: c.removeMainPhoto,
          //     ),
          //   ),
          if (c.hasMainPhoto) const SizedBox(width: 10),
          Expanded(
            flex: c.hasMainPhoto ? 2 : 1,
            child: Row(
              children: [
                if (c.hasMainPhoto)
                _photoPreview(
                  path: c.mainPhotoPath.value!,
                  showMainBadge: true,
                  onRemove: c.removeMainPhoto,
                ),
                _dottedUploadBox(
                  icon: ProjectImages.addPhotos,
                  title: c.hasMainPhoto ? 'Replace Photo' : 'Add Main Photo',
                  subtitle: 'JPG, PNG or WEBP, Max size 5 MB',
                  onTap: c.hasMainPhoto ? c.replaceMainPhoto : c.pickMainPhoto,
                ),
              ],
            ),
          ),
        ],
      ),
    );*/
  }

  Widget _additionalGrid(AddListingPhotosController c) {
    final canAdd = c.additionalCount < AddListingPhotosController.maxPhotos;
    final itemCount = c.additionalCount + (canAdd ? 1 : 0);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: itemCount,
      itemBuilder: (_, index) {
        if (index < c.additionalCount) {
          return _photoPreview(
            path: c.additionalPhotoPaths[index],
            onRemove: () => c.removeAdditionalPhoto(index),
          );
        }
        return _dashedUploadBox(
          icon: ProjectImages.add,
          title: 'Add Photo',
          compact: true,
          onTap: c.addAdditionalPhoto,
        );
      },
    );
  }

  Widget _photoPreview({
    required String path,
    bool showMainBadge = false,
    required VoidCallback onRemove,
  }) {
    print('path==$path');
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child:
          path.contains("uploads") ?
              Image.network(path,fit: BoxFit.cover,):
          Image.file(File(path), fit: BoxFit.cover),
        ),
        if (showMainBadge)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColor.primaryColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Main',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        Positioned(
          top: 6,
          right: 6,
          child: InkWell(
            onTap: onRemove,
            child:
            SvgPicture.asset(ProjectImages.removePhoto,width: 22,height: 22,fit: BoxFit.fill,)

            /*Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),*/
          ),
        ),
      ],
    );
  }

  Widget _dottedUploadBox({
    required String icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    required AddListingPhotosController c,
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        color: AppColor.primaryColor,
        strokeWidth: 1.5,
        dashPattern: const [6, 4],
        borderType: BorderType.RRect,
        radius: const Radius.circular(16),
        child: Container(
          height: 150,
          width: 320,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [

              /// PHOTO
              if (c.hasMainPhoto) ...[
                SizedBox(
                  width: 150,
                  height: 120,
                  child: _photoPreview(
                    path:c.mainPhotoPath.value!,
                    showMainBadge: true,
                    onRemove: c.removeMainPhoto,
                  ),
                ),

                const SizedBox(width: 12),
              ],

              /// RIGHT SIDE CONTENT
              Expanded(
                child: SizedBox(
                  width: c.hasMainPhoto ? 130 : 280,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffFAFAFA),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(compact ? 8 : 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          SvgPicture.asset(
                            icon,
                            height: 50,
                            width: 50,
                          ),

                          SizedBox(height: compact ? 6 : 5),

                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: compact ? 11 : 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          if (subtitle != null && !compact) ...[
                            // const SizedBox(height: 4),

                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

/*  Widget _dottedUploadBox({
    required String icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    required AddListingPhotosController c,
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        color: AppColor.primaryColor,
        strokeWidth: 1.5,
        dashPattern: const [6, 4],
        borderType: BorderType.RRect,
        radius: const Radius.circular(10),
        child: Row(
          children: [
            if (c.hasMainPhoto) ...[
              _photoPreview(
                path: c.mainPhotoPath.value!,
                showMainBadge: true,
                onRemove: c.removeMainPhoto,
              ),

              const SizedBox(width: 10),
            ],
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xffFAFAFA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(compact ? 8 : 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      icon,
                      height: 50,
                      width: 50,
                    ),

                    SizedBox(height: compact ? 6 : 8),

                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: compact ? 11 : 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    if (subtitle != null && !compact) ...[
                      const SizedBox(height: 4),

                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      )*//*Container(
        decoration: BoxDecoration(
          color: const Color(0xffFAFAFA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColor.primaryColor, width: 1),
          // border: Border.all(color: const Color(0xffD1D5DB), width: 1.5),
        ),
        child: Padding(
            padding: EdgeInsets.all(compact ? 8 : 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(icon,height: 50,width: 50,),
                // Icon(icon, color: AppColor.primaryColor, size: compact ? 28 : 32),
                SizedBox(height: compact ? 6 : 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null && !compact) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: const Color(0xff9CA3AF),
                      fontSize: 9,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
        )*//*,
    );
  }*/
  Widget _dashedUploadBox({
    required String icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        color: AppColor.primaryColor,
        strokeWidth: 1.5,
        dashPattern: const [6, 4],
        borderType: BorderType.RRect,
        radius: const Radius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xfffbfbfe),
            borderRadius: BorderRadius.circular(10),
            // border: Border.all(color: AppColor.primaryColor, width: 1),
            // border: Border.all(color: const Color(0xffD1D5DB), width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(child: SvgPicture.asset(icon,height: 19,width: 19,)),
              // Icon(icon, color: AppColor.primaryColor, size: compact ? 28 : 32),
              SizedBox(height: compact ? 6 : 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null && !compact) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: const Color(0xff9CA3AF),
                    fontSize: 9,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
          ),
      ),
    );
  }

  Widget _authorityDocumentSection(AddListingPhotosController c) {
    final pickedName = c.authorityDocumentName.value;
    final existingName = c.existingAuthorityDocumentName.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Authority / Ownership Document',
                style: addListingSectionTitleStyle()),
            const SizedBox(width: 6),
            Text(
              '(Optional & Private)',
              style: addListingSubheadingStyle().copyWith(fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Visible only to you and admin reviewers — never shown publicly. Accepts PDF, JPG, PNG or WEBP.',
          style: addListingSubheadingStyle().copyWith(fontSize: 10),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: c.pickAuthorityDocument,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xffFAFAFA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColor.primaryColor.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined,
                    color: AppColor.primaryColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    pickedName ??
                        (existingName != null
                            ? 'Uploaded: $existingName (Tap to replace)'
                            : 'Tap to upload ownership or authority proof'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: pickedName != null || existingName != null
                          ? AppColor.primaryColor
                          : AppColor.textColor,
                    ),
                  ),
                ),
                if (pickedName != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: c.removeAuthorityDocument,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _photoTipsBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF3F6FE),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(ProjectImages.photoTips,height: 29,width: 29,),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Photo Tips',
                      style: GoogleFonts.poppins(
                        color: AppColor.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    ...[
                      'Use Natural Light for better results',
                      'Take photos from different angles',
                      'Show all important areas of the property',
                    ].map(
                          (tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('•  ', style: addListingSubheadingStyle()),
                            Flexible(child: Text(tip, style: GoogleFonts.poppins(
                              color: AppColor.textColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              // height: 1.4,
                            ))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // const SizedBox(height: 10),

        ],
      ),
    );
  }
}
