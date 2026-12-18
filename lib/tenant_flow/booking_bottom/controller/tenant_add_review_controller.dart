import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';

import '../../../utils/app_color.dart';

class TenantAddReviewController extends GetxController {
  late final TenantBookingArgs booking;

  final RxInt rating = 0.obs;
  final TextEditingController reviewController = TextEditingController();
  final RxInt charCount = 0.obs;
  final RxList<String> photoPaths = <String>[].obs;
  static const int maxPhotos = 3;


  final ImagePicker _picker = ImagePicker();
  static const int maxChars = 250;


  static const List<String> ratingLabels = [
    '',
    'Poor',
    'Fair',
    'Good',
    'Great',
    'Excellent',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is TenantBookingArgs) {
      booking = args;
    } else if (args is Map<String, dynamic>) {
      booking = TenantBookingArgs.fromMap(args);
    } else {
      booking = TenantBookingArgs.fromMap({});
    }
    reviewController.addListener(() {
      if (reviewController.text.length > maxChars) {
        reviewController.text = reviewController.text.substring(0, maxChars);
        reviewController.selection = TextSelection.fromPosition(
          TextPosition(offset: reviewController.text.length),
        );
      }
      charCount.value = reviewController.text.length;
    });
  }

  @override
  void onClose() {
    reviewController.dispose();
    super.onClose();
  }

  void setRating(int value) => rating.value = value;

  String get ratingLabel =>
      rating.value > 0 && rating.value < ratingLabels.length
          ? ratingLabels[rating.value]
          : '';
  void addPhoto() {
    if (photoPaths.length >= maxPhotos) {
      Get.snackbar(
        'Photos',
        'You can upload up to $maxPhotos photos.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(22),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "Upload Photo",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [

                  Expanded(
                    child: _pickerTile(
                      icon: Icons.camera_alt_rounded,
                      title: "Camera",
                      onTap: () {
                        Get.back();
                        pickFromCamera();
                      },
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: _pickerTile(
                      icon: Icons.photo_library_rounded,
                      title: "Gallery",
                      onTap: () {
                        Get.back();
                        pickFromGallery();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pickerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: const Color(0xffF8F8F8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xffE5E7EB),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: AppColor.primaryColor,
            ),

            const SizedBox(height: 10),

            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColor.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Camera
  Future<void> pickFromCamera() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (image != null) {
      photoPaths.add(image.path);
    }
  }

  /// Gallery
  Future<void> pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image != null) {
      photoPaths.add(image.path);
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < photoPaths.length) {
      photoPaths.removeAt(index);
    }
  }
  // void addPhoto() {
  //   if (photoPaths.length >= maxPhotos) {
  //     Get.snackbar('Photos', 'You can upload up to $maxPhotos photos.',
  //         snackPosition: SnackPosition.BOTTOM);
  //     return;
  //   }
  //   photoPaths.add('placeholder_${photoPaths.length}');
  // }
  //
  // void removePhoto(int index) {
  //   if (index >= 0 && index < photoPaths.length) {
  //     photoPaths.removeAt(index);
  //   }
  // }

  void submitReview() {
    if (rating.value == 0) {
      Get.snackbar('Rating', 'Please select a star rating.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    Get.back();
    Get.snackbar('Thank you', 'Your review has been submitted.',
        snackPosition: SnackPosition.BOTTOM);
  }
}
