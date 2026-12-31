import 'package:file_picker/file_picker.dart';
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

  // For edit mode - track existing images and retained image IDs from API
  final RxList<String> existingImageUrls = <String>[].obs;
  final RxString existingMainImageUrl = ''.obs;
  final RxnInt existingMainImageId = RxnInt();
  final RxList<int> existingAdditionalImageIds = <int>[].obs;

  // Optional private authority/ownership document (Sale only)
  final RxnString authorityDocumentPath = RxnString();
  final RxnString authorityDocumentName = RxnString();
  final RxnString existingAuthorityDocumentName = RxnString();

  final RxString purpose = 'rent'.obs;

  bool get isSale => purpose.value == 'sale';

  void _syncPurposeFromBasic() {
    if (Get.isRegistered<AddListingBasicController>()) {
      final basic = Get.find<AddListingBasicController>();
      purpose.value = basic.purpose.value;
      ever<String>(basic.purpose, (val) => purpose.value = val);
    }
  }

  List<int> get retainedImageIds {
    final ids = <int>[];
    if (existingMainImageId.value != null &&
        existingMainImageUrl.value.isNotEmpty) {
      ids.add(existingMainImageId.value!);
    }
    ids.addAll(existingAdditionalImageIds);
    return ids;
  }

  int get additionalCount => additionalPhotoPaths.length;

  bool get hasMainPhoto => mainPhotoPath.value != null || existingMainImageUrl.value.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    _syncPurposeFromBasic();
    _checkEditMode();
  }

  void _checkEditMode() {
    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      final listingData = args['listingData'];

      if (listingData != null) {
        final listingPurpose = listingData['purpose']?.toString().toLowerCase();
        if (listingPurpose == 'sale' || listingPurpose == 'rent') {
          purpose.value = listingPurpose!;
        }
      }
      
      if (listingData != null && listingData['images'] != null) {
        final images = listingData['images'] as List;
        
        for (var img in images) {
          final imageUrl = img['imageUrl']?.toString() ?? '';
          final isMain = img['isMain'] == true;
          final imageId = img['id'] is int
              ? img['id'] as int
              : int.tryParse(img['id']?.toString() ?? '');
          print('imageUrl==$imageUrl');
          print('listingData==${listingData['images']}');

          if (isMain) {
            existingMainImageUrl.value = imageUrl;
            existingMainImageId.value = imageId;
            mainPhotoPath.value = AppConstant.imageUrl + existingMainImageUrl.value;
          } else {
            existingImageUrls.add(imageUrl);
            if (imageId != null) {
              existingAdditionalImageIds.add(imageId);
            }
          }
        }
      }
      if (listingData != null && listingData['saleDocuments'] is List) {
        final docs = listingData['saleDocuments'] as List;
        if (docs.isNotEmpty && docs.first is Map) {
          existingAuthorityDocumentName.value =
              docs.first['originalName']?.toString() ?? 'Authority Document';
        }
      }
    }
  }

  Future<void> pickMainPhoto() async {
    final file = await _pickImage();
    if (file != null) {
      mainPhotoPath.value = file.path;
      existingMainImageUrl.value = '';
      existingMainImageId.value = null;
    }
  }

  Future<void> replaceMainPhoto() async => pickMainPhoto();

  void removeMainPhoto() {
    mainPhotoPath.value = null;
    existingMainImageUrl.value = '';
    existingMainImageId.value = null;
  }

  Future<void> pickAuthorityDocument() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
    );
    final file = result?.files.single;
    if (file?.path != null && file!.path!.isNotEmpty) {
      authorityDocumentPath.value = file.path;
      authorityDocumentName.value = file.name;
    }
  }

  void removeAuthorityDocument() {
    authorityDocumentPath.value = null;
    authorityDocumentName.value = null;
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
