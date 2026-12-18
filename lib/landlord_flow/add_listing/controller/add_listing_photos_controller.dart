import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_review_screen.dart';
import 'package:stay_prime/utils/app_constant.dart';

import 'add_listing_basic_controller.dart';

class AddListingPhotosController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  static const int maxPhotos = 20;

  final RxnString mainPhotoPath = RxnString();
  final RxList<String> additionalPhotoPaths = <String>[].obs;
  
  // For edit mode - track existing images from API
  final RxList<String> existingImageUrls = <String>[].obs;
  final RxString existingMainImageUrl = ''.obs;

  int get additionalCount => additionalPhotoPaths.length;

  bool get hasMainPhoto => mainPhotoPath.value != null || existingMainImageUrl.value.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    _checkEditMode();
  }

  void _checkEditMode() {
    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      final listingData = args['listingData'];
      
      if (listingData != null && listingData['images'] != null) {
        final images = listingData['images'] as List;
        
        for (var img in images) {
          final imageUrl = img['imageUrl']?.toString() ?? '';
          final isMain = img['isMain'] == true;
          print('imageUrl==$imageUrl');
          print('listingData==${listingData['images']}');

          if (isMain) {
            existingMainImageUrl.value =imageUrl;
            mainPhotoPath.value = AppConstant.imageUrl + existingMainImageUrl.value;
          } else {
            existingImageUrls.add( imageUrl);
          }
        }
      }
    }
  }

  Future<void> pickMainPhoto() async {
    final file = await _pickImage();
    if (file != null) mainPhotoPath.value = file.path;
  }

  Future<void> replaceMainPhoto() async => pickMainPhoto();

  void removeMainPhoto() {
    mainPhotoPath.value = null;
    existingMainImageUrl.value = '';
  }

  Future<void> addAdditionalPhoto() async {
    if (additionalCount >= maxPhotos) {
      Get.snackbar(
        'Photos',
        'You can add up to $maxPhotos photos',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final file = await _pickImage();
    if (file != null) additionalPhotoPaths.add(file.path);
  }

  void removeAdditionalPhoto(int index) {
    if (index < 0 || index >= additionalPhotoPaths.length) return;
    additionalPhotoPaths.removeAt(index);
  }

  Future<XFile?> _pickImage() async {
    try {
      return await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
    } catch (_) {
      Get.snackbar('Photos', 'Could not pick image', snackPosition: SnackPosition.BOTTOM);
      return null;
    }
  }

  void onNext() {
    if (!hasMainPhoto) {
      Get.snackbar(
        'Main Photo',
        'Please add a main photo',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (!Get.isRegistered<AddListingBasicController>()) {
      Get.put(AddListingBasicController());
    }
    // Pass edit mode data to next screen
    Get.to(
      () => AddListingReviewScreen(),
      arguments: Get.arguments, // Forward the edit arguments
    );
  }

  List<String> get allPhotoPaths {
    final list = <String>[];
    if (mainPhotoPath.value != null) list.add(mainPhotoPath.value!);
    list.addAll(additionalPhotoPaths);
    return list;
  }
}
