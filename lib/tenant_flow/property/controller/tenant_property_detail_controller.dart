import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/property/model/tenant_listing_detail_model.dart';
import 'package:stay_prime/utils/images.dart';

import 'package:stay_prime/utils/listing_utils.dart';
import '../../../landlord_flow/profile/screen/profile_screen.dart';
import '../../../utils/app_constant.dart';
import '../../dashboard/model/tenant_listing_model.dart';
import '../../inquiry_chat/screen/inquiry_chat_screen.dart';
import '../../saved_booking/controller/save_booking_list_controller.dart';
import '../model/get_listing_review_model.dart';

class TenantAmenityItem {
  TenantAmenityItem({required this.label, required this.iconPath});
  final String label;
  final String iconPath;
}

class TenantReviewItem {
  TenantReviewItem({
    required this.name,
    required this.rating,
    required this.comment,
    this.avatarAsset,
  });
  final String name;
  final String rating;
  final String comment;
  final String? avatarAsset;
}

class TenantPropertyDetailController extends GetxController {
  final RxBool isFavorite = false.obs;
  final RxBool showAllAmenities = false.obs;
  final RxBool showAvailabilityCalendar = false.obs;
  final RxInt imageIndex = 0.obs;

  final RxString availableFromLabel = '27 May 2026'.obs;
  final RxString minimumStay = '3 Month'.obs;
  final RxString leaseType = 'Monthly'.obs;
  final Rx<DateTime> calendarMonth = DateTime.now().obs;
  // final Rx<DateTime> calendarMonth = DateTime(2026, 5).obs;
  final Rx<DateTime?> selectedAvailableDate = DateTime.now().obs;
  // final Rx<DateTime?> selectedAvailableDate = DateTime(2026, 5, 1).obs;

  late final String propertyId;
  late final String title;
  late final String price;
  late final String address;
  late final String rating;
  late final int reviewCount;
  late final String beds;
  late final String baths;
  late final String sqft;
  late final String furnished;
  late final String imageAsset;

  final List<String> galleryImages = [];

  final List<TenantAmenityItem> previewAmenities = [
    TenantAmenityItem(label: 'WiFi', iconPath: ProjectImages.wifiWithoutBg),
    TenantAmenityItem(label: 'Kitchen', iconPath: ProjectImages.kitchen),
    TenantAmenityItem(label: 'Washer', iconPath: ProjectImages.washingWithoutBg),
    TenantAmenityItem(label: 'AC', iconPath: ProjectImages.acIconWithoutBg),
    TenantAmenityItem(label: 'Elevator', iconPath: ProjectImages.elevator),
  ];

  final List<TenantAmenityItem> allAmenities = [
    TenantAmenityItem(label: 'WiFi', iconPath: ProjectImages.wifiWithoutBg),
    TenantAmenityItem(label: 'Kitchen', iconPath: ProjectImages.kitchen),
    TenantAmenityItem(label: 'Washer', iconPath: ProjectImages.washingWithoutBg),
    TenantAmenityItem(label: 'AC', iconPath: ProjectImages.acIconWithoutBg),
    TenantAmenityItem(label: 'Elevator', iconPath: ProjectImages.elevator),
    TenantAmenityItem(label: 'Parking', iconPath: ProjectImages.parking),
    TenantAmenityItem(label: 'TV', iconPath: ProjectImages.tvWithoutBg),
    TenantAmenityItem(label: 'Geyser', iconPath: ProjectImages.geyserWithoutBg),
    TenantAmenityItem(label: 'Security', iconPath: ProjectImages.security),
    TenantAmenityItem(label: 'Power Backup', iconPath: ProjectImages.powerBackup),
    TenantAmenityItem(label: 'Pool', iconPath: ProjectImages.pool),
    TenantAmenityItem(label: 'Pet Friendly', iconPath: ProjectImages.petFrnd),
    TenantAmenityItem(label: 'Gym', iconPath: ProjectImages.gym),
    TenantAmenityItem(label: 'Refrigerator', iconPath: ProjectImages.refrigerator),
    TenantAmenityItem(label: 'Furnished', iconPath: ProjectImages.furnished),
    TenantAmenityItem(label: 'Balcony', iconPath: ProjectImages.balcony),
    TenantAmenityItem(label: 'Heating', iconPath: ProjectImages.geyserWithoutBg),
    TenantAmenityItem(label: 'Smoke Alarm', iconPath: ProjectImages.smokeAlarm),
    TenantAmenityItem(label: 'Fire Safety', iconPath: ProjectImages.fireSafety),
    TenantAmenityItem(label: 'Water Supply', iconPath: ProjectImages.waterSupply),
  ];

  final List<TenantReviewItem> reviews = [
    TenantReviewItem(
      name: 'Sarah M.',
      rating: '5.0',
      comment: 'Great location and the host was very responsive. Would recommend!',
      avatarAsset: ProjectImages.sarahPerson,
    ),
    TenantReviewItem(
      name: 'Daniel M.',
      rating: '4.0',
      comment: 'Clean apartment, exactly as shown in photos.',
      avatarAsset: ProjectImages.reviewPerson,
    ),
  ];

  static const String aboutText =
      'Welcome to this modern room near Howard Street. Perfect for professionals and students. The space includes a comfortable bed, workspace, and access to shared amenities. Close to public transport and local cafes.';
  final RxList<Items> listing = <Items>[].obs;
RxString listingIdGet = "".obs;
  @override
  void onInit() {
    super.onInit();
    // final args = Get.arguments as Map<String, dynamic>? ?? {};
    final String listingId = Get.arguments as String? ?? '';

    debugPrint('Listing ID: $listingId');
    listingIdGet.value = listingId;
    fetchListingDetail(listingId);
    recordListingView(listingId);
  }
    //
    // propertyId = args['id'] as String? ?? '1';
    // title = args['title'] as String? ?? 'Modern Room Near 75 Howard Street';
    // price = args['price'] as String? ?? '\$250';
    // address = args['address'] as String? ?? '75 Howard St, San Francisco';
    // rating = args['rating'] as String? ?? '4.9';
    // reviewCount = args['reviewCount'] as int? ?? 18;
    // beds = args['beds'] as String? ?? '1 Bed';
    // baths = args['baths'] as String? ?? '1 Bath';
    // sqft = args['sqft'] as String? ?? '250 Sqft';
    // furnished = args['furnished'] as String? ?? 'Furnished';
    // imageAsset = args['imageAsset'] as String? ?? ProjectImages.propertyImg;
    // isFavorite.value = args['isFavorite'] as bool? ?? false;
    //
    // galleryImages.assignAll([
    //   imageAsset,
    //   ProjectImages.propertyDetailsTenant,
    //   ProjectImages.propertyDetailsTenant,
    //   ProjectImages.wishListImg,
    //   ProjectImages.wishListImg,
    //   ProjectImages.wishListImg,
    // ]);




  bool isListingFavorited(String listingId) {
    if (!Get.isRegistered<SaveBookingListController>()) return false;
    final wishlistController = Get.find<SaveBookingListController>();
    return wishlistController.wishlistItemsApi
        .any((e) => e.listingId.toString() == listingId);
  }


  final RxBool isLoading = false.obs;
  final Rxn<TenantListingDetailDataModel> listingDetail = Rxn<TenantListingDetailDataModel>();
  final RxList<GetListingReviewItems> reviewList = <GetListingReviewItems>[].obs;
  final RxString averageRating = '0'.obs;
  final RxInt reviewsCount = 0.obs;

// Pagination
  final RxInt currentPage = 1.obs;
  final RxBool hasNextPage = false.obs;
  final RxBool isLoadingMore = false.obs;


  // In controller, add this getter
  List<String> get imageUrls =>
      listingDetail.value?.images?.map((e) => e.imageUrl ?? '').toList() ?? [];


  Future<void> fetchListingDetail(String listingId) async {
    isLoading.value = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final url =
          "${AppConstant.baseUrl}${AppConstant.publicListing}$listingId";

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          if (token != null && token.isNotEmpty)
            "Authorization": "Bearer $token",
        },
      );

      debugPrint("Status: ${response.statusCode}");
      debugPrint("url: $url");

      if (response.statusCode == 200) {
        final model =
        TenantListingDetailModel.fromJson(jsonDecode(response.body));
        listingDetail.value = model.data;

        if (listingDetail.value?.purpose != 'sale') {
          getReviewApi(listingId);
        }
      } else {
        debugPrint("Error: ${response.body}");
      }
    } catch (e) {
      debugPrint("Detail API error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> recordListingView(String listingId) async {
    if (listingId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final url = "${AppConstant.baseUrl}${AppConstant.tenantListings}/$listingId/views";
      await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          if (token.isNotEmpty) "Authorization": "Bearer $token",
        },
      );
    } catch (e) {
      debugPrint("recordListingView error: $e");
    }
  }

  Future<void> openChatWithSeller() async {
    final item = listingDetail.value;
    if (item == null) return;
    final imgPath = imageUrls.isNotEmpty ? imageUrls.first : '';
    final resolvedImg = ListingUtils.resolveImageUrl(imgPath);
    final location = [item.city, item.state, item.country]
        .where((e) => e != null && e.isNotEmpty)
        .join(', ');

    await TenantAccessGuard.openSaleChat({
      'listingId': item.listingId ?? listingIdGet.value,
      'propertyTitle': item.title ?? 'Property for Sale',
      'address': location.isNotEmpty ? location : (item.address1 ?? ''),
      'imageAsset': resolvedImg,
      'name': item.owner?.name ?? 'Seller',
      'avatar': ListingUtils.resolveImageUrl(item.owner?.profilePicUrl),
      'userId': item.owner?.id ?? 0,
      'purpose': 'sale',
      'salePrice': item.salePrice ?? '0',
      'currency': item.currency ?? 'XAF',
      'city': item.city ?? '',
      'state': item.state ?? '',
      'country': item.country ?? '',
      'listingCode': item.listingId ?? listingIdGet.value,
      'whichCall': 'sale',
    });
  }

  Future<bool> reportSaleListing(String reason, String details) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      if (token.isEmpty) {
        Get.snackbar(
          'Login Required',
          'Please login to report a listing.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      final url = '${AppConstant.baseUrl}${AppConstant.saleReports}';
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'listingId': listingDetail.value?.listingId ?? listingIdGet.value,
          'reason': reason.trim(),
          if (details.trim().isNotEmpty) 'details': details.trim(),
        }),
      );
      final body = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          'Report Sent',
          'Thank you. Our moderation team will review this listing.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      } else {
        Get.snackbar(
          'Error',
          body['message']?.toString() ?? 'Could not submit report',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not submit report', snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  void toggleFavorite() => isFavorite.value = !isFavorite.value;
  void toggleAmenities() => showAllAmenities.value = !showAllAmenities.value;

  void selectAvailableDate(DateTime date) {
    selectedAvailableDate.value = date;
    availableFromLabel.value = '${date.day} ${_monthName(date.month)} ${date.year}';
    showAvailabilityCalendar.value = false;
  }

  void onReserve(String name,String address,String price,String securityDeposit,
      String beds,String baths,String sqft,String furnished,String moveInDate,
      String stayType,String leaseType,String imageAsset,String listingId, {
      int? ownerId,
      String? ownerName,
      String? ownerAvatar,
      int? enquiryId,
  }) {
    print('name====$name');
    TenantAccessGuard.openReserveFlowNew({
      // 'propertyId': propertyId,
      'title': name,
      'address': address,
      'price': price,
      'securityDeposit': securityDeposit,
      'beds': beds,
      'baths': baths,
      'sqft': sqft,
      'furnished': furnished,
      'moveInDate': moveInDate,
      'stayType': stayType,
      'leaseType': leaseType,
      'imageAsset': imageAsset,
      'listingId': listingId,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerAvatar': ownerAvatar,
      'enquiryId': enquiryId,
      // 'title': title,
      // 'address': address,
      // 'price': price,
      // 'beds': beds,
      // 'baths': baths,
      // 'sqft': sqft,
      // 'furnished': furnished,
      // 'imageAsset': imageAsset,
      // 'monthlyRent': 120,
      // 'securityDeposit': 120,
      // 'serviceFee': 120,
    });
  }

  String _monthName(int m) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return months[m - 1];
  }



  Future<void> addFavoritesListing(String listingId) async {
    print('listingId===$listingId');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        Get.snackbar(
          'Login Required',
          'Please login first',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      String url = AppConstant.baseUrl + AppConstant.addFavoritesListing;

      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode({
          "listingId": listingId,
        }),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('addFavoritesListing Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final bool isFavorited =
            data['data']?['isFavorited'] ?? false;


        debugPrint('addFavoritesListing isFavorited: $isFavorited');

        listingDetail.value?.favCount =
        isFavorited ? 1 : 0;

        listingDetail.refresh();
        update();

        if (Get.isRegistered<SaveBookingListController>()) {
          final wishlistController = Get.find<SaveBookingListController>();

          wishlistController.getWishListApi();
        }


      } else {
        final data = jsonDecode(response.body);

        Get.snackbar(
          'Error',
          data['message'] ?? 'Something went wrong',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error addFavoritesListing: $e');
      // final data = jsonDecode(response.body);
      // Get.snackbar(
      //   'Error',
      //   data['message'] ?? 'Something went wrong',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    }
  }

  Future<void> getReviewApi(String listingId, {int page = 1}) async {
    if (page == 1) {
      isLoading.value = true;
      reviewList.clear();
    } else {
      isLoadingMore.value = true;
    }

    try {
      final url =
          "${AppConstant.baseUrl}${AppConstant.addRating}$listingId/reviews?page=$page&limit=10";

      final response = await http.get(
        Uri.parse(url),
        headers: {"Accept": "application/json"},
      );

      debugPrint("getReviewApi Status: ${response.statusCode}");
      debugPrint("getReviewApi URL: $url");

      if (response.statusCode == 200) {
        final model = GetListingReviewModel.fromJson(jsonDecode(response.body));
        final items = model.data?.items ?? [];

        if (page == 1) {
          reviewList.assignAll(items);
        } else {
          reviewList.addAll(items);
        }

        averageRating.value = model.data?.averageRating ?? '0';
        reviewsCount.value = model.data?.reviewsCount ?? 0;
        hasNextPage.value = model.data?.pagination?.hasNextPage ?? false;
        currentPage.value = page;

        debugPrint("Reviews count: ${reviewList.length}");
      } else {
        debugPrint("Error: ${response.body}");
      }
    } catch (e) {
      debugPrint("getReviewApi error: $e");
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void loadMoreReviews() {
    if (hasNextPage.value && !isLoadingMore.value) {
      getReviewApi(listingIdGet.value, page: currentPage.value + 1);
    }
  }


  void enquiryPageCalling(
      String listingId,
      String name,
      String avatar,
      String propertyTitle,
      String address,
      String imageAsset,
      String checkIn,
      String whichCall,
      bool isOnline,
      int userId,
      int enquiryId,
      ) async {

    debugPrint('====enquiryPageCalling=======');

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      Get.snackbar(
        'Login Required',
        'Please login first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.to(
          () => InquiryChatScreen(),
      arguments: {
        'listingId': listingId,
        'name': name,
        'avatar': avatar,
        'propertyTitle': propertyTitle,
        'address': address,
        'imageAsset': imageAsset,
        'checkIn': checkIn,
        'whichCall': whichCall,
        'isOnline': isOnline,
        'userId': userId,
          "enquiryId":enquiryId
        // 'enquiryId': '1',
      },
    );
  }


  void viewLandlordProfile(int id,String name,String image,String email,String mobile)async{
    debugPrint('======viewLandlordProfile======');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      Get.snackbar(
        'Login Required',
        'Please login first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }


    Get.to(() => ProfileScreen(
      isViewOnly: true,
      landlordId: id > 0 ? id : null,
      landlordName: name,
      landlordPhoto: image,
      landlordEmail:email,
      landlordMobile: mobile,
    ));
  }


}
