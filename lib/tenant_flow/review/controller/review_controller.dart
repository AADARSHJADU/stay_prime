import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/app_constant.dart';
import '../../booking/model/get_tenant_booking_detail_model.dart';

class ReviewController extends GetxController {

  // Rating
  final RxInt rating = 0.obs;

  // Review text
  final TextEditingController commentController = TextEditingController();
  final RxInt charCount = 0.obs;
  static const int maxChars = 250;

  // Photos
  final RxList<File> selectedPhotos = <File>[].obs;
  static const int maxPhotos = 3;

  // Loading
  final RxBool isSubmitting = false.obs;

  final List<String> ratingLabels = [
    '', 'Poor', 'Fair', 'Good', 'Great', 'Excellent'
  ];

  // Args from previous screen
  String listingId = '';
  String bookingId = '';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    listingId = args['listingId'] as String? ?? '';
    bookingId = args['bookingId'] as String? ?? '';
    debugPrint('listingId: $listingId');
    commentController.addListener(() {
      charCount.value = commentController.text.length;
    });
    fetchListingDetail(listingId);
  }

  void setRating(int value) {
    rating.value = value;
  }

  String get ratingLabel => rating.value > 0 ? ratingLabels[rating.value] : '';

  Future<void> pickPhoto() async {
    if (selectedPhotos.length >= maxPhotos) {
      Get.snackbar(
        'Limit Reached',
        'You can upload up to $maxPhotos photos only',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked != null) {
      selectedPhotos.add(File(picked.path));
    }
  }
 
  void removePhoto(File file) {
    selectedPhotos.remove(file);
  }

  Future<void> submitReview() async {
    print('rating===${rating.value}');

    try {
      isSubmitting.value = true;


      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      print('token===$token');

      if (token == null || token.isEmpty) {
        Get.snackbar(
          'Login Required',
          'Please login first',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      if (rating.value == 0) {
        Get.snackbar('Rating', 'Please select a star rating.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final url = "${AppConstant.baseUrl}${AppConstant.addRating}$listingId/reviews";


      final request = http.MultipartRequest('POST', Uri.parse(url));

      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      request.fields['rating'] = rating.value.toString();
      request.fields['comment'] = commentController.text.trim();

      // Photos attach karo
      for (int i = 0; i < selectedPhotos.length; i++) {
        final file = selectedPhotos[i];
        final multipartFile = await http.MultipartFile.fromPath(
          'review_images',
          file.path,
          contentType: http.MediaType('image', 'jpeg'),
        );
        request.files.add(multipartFile);
      }

      debugPrint('submitReview URL: $url');
      debugPrint('listingId: $listingId');
      debugPrint('bookingId: $bookingId');
      debugPrint('rating: ${rating.value}');
      debugPrint('review: ${commentController.text}');
      debugPrint('photos count: ${selectedPhotos.length}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('submitReview status: ${response.statusCode}');
      debugPrint('submitReview body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.back();
        Get.snackbar(
          'Review Submitted',
          'Thank you for your feedback!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        final data = jsonDecode(response.body);
        debugPrint('add review api ${ data['message']}');
        Get.snackbar(
          'Error',
          data['message'] ?? 'Something went wrong',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error submitReview: $e');
      // Get.snackbar(
      //   'Error',
      //   'Failed to submit review',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    } finally {
      isSubmitting.value = false;
    }
  }

  void resetForm() {
    rating.value = 0;
    commentController.clear();
    charCount.value = 0;
    selectedPhotos.clear();
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }

  final RxBool isLoading = false.obs;
  final Rxn<GetTenantBookingDetailDataModel> listingDetail = Rxn<GetTenantBookingDetailDataModel>();

  Future<void> fetchListingDetail(String listingId ) async {

    isLoading.value = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final url =
          "${AppConstant.baseUrl}${AppConstant.getBookingDetail}$listingId";

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("Status: ${response.statusCode}");
      debugPrint("url: $url");

      if (response.statusCode == 200) {
        final model =
        GetTenantBookingDetailModel.fromJson(jsonDecode(response.body));
        debugPrint("model: $model");

        listingDetail.value = model.data!;

        debugPrint("response: ${listingDetail.value}");
        // debugPrint("stayType: ${listingDetail.value?.stayType.toString()}");
        // debugPrint("enquiryId: ${model.data!.enquiryId.toString()}");
      } else {
        debugPrint("Error: ${response.body}");
      }
    } catch (e) {
      debugPrint("Detail API error: $e");
    } finally {
      isLoading.value = false;
    }
  }

}