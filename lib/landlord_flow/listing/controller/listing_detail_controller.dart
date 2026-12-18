import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/inquiries/screen/chat_screen.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../utils/app_constant.dart';
import '../model/view_listing_model.dart';

class RecentInquiryItem {
  RecentInquiryItem({
    required this.id,
    required this.name,
    required this.interestText,
    required this.timeAgo,
  });

  final String id;
  final String name;
  final String interestText;
  final String timeAgo;
}

class ListingDetailData {
  ListingDetailData({
    required this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.securityDeposit,
    required this.statusLabel,
    required this.imagePath,
    required this.imageBadge,
    required this.views,
    required this.inquiries,
    required this.favorites,
    required this.shares,
    required this.propertyType,
    required this.furnishing,
    required this.area,
    required this.rentPrice,
    required this.depositDetail,
    required this.availableFrom,
    required this.amenityIcons,
    required this.moreAmenitiesCount,
    required this.recentInquiries,
  });

  final String id;
  final String title;
  final String location;
  final String price;
  final String securityDeposit;
  final String statusLabel;
  final String imagePath;
  final String imageBadge;
  final int views;
  final int inquiries;
  final int favorites;
  final int shares;
  final String propertyType;
  final String furnishing;
  final String area;
  final String rentPrice;
  final String depositDetail;
  final String availableFrom;
  final List<String> amenityIcons;
  final int moreAmenitiesCount;
  final List<RecentInquiryItem> recentInquiries;
}

class ListingDetailController extends GetxController {
  final Rx<ViewListingDataModel?> listingDetail = Rx<ViewListingDataModel?>(null);
  final RxBool isLoading = true.obs;
  late String listingId;

  @override
  void onInit() {
    super.onInit();
    listingId = (Get.arguments is Map ? (Get.arguments as Map)['id'] : null)?.toString() ?? '1';
    _fetchListingDetail(listingId);
  }

  // Status string
  String get statusLabel {
    if (listingDetail.value?.isArchived == true) return 'Archived';
    switch (listingDetail.value?.status) {
      case 'approved': return 'Active';
      case 'pending':  return 'Under Review';
      case 'rejected': return 'Rejected';
      default:         return listingDetail.value?.status ?? '';
    }
  }

  // Main image URL
  String? get mainImageUrl {
    final images = listingDetail.value?.images ?? [];
    if (images.isEmpty) return null;
    return images.firstWhere(
          (img) => img.isMain == true,
      orElse: () => images.first,
    ).imageUrl;
  }

  // All images list
  List<Images> get allImages => listingDetail.value?.images ?? [];

  // Image badge (1/total)
  String get imageBadge => '1/${allImages.length}';

  // Location string
  String get location {
    final d = listingDetail.value;
    return [d?.address1, d?.city, d?.state]
        .where((e) => e != null && e.isNotEmpty)
        .join(', ');
  }

  // Price string
  String get price {
    final d = listingDetail.value;
    if (d?.rentPrice == null) return 'N/A';

    final price = double.tryParse(d!.rentPrice.toString());

    final formattedPrice = price != null && price == price.toInt()
        ? price.toInt().toString()
        : price.toString();

    final unit = (d.rentPriceUnit ?? 'month')
        .replaceFirst('per_', '');

    final formattedUnit =
        unit[0].toUpperCase() + unit.substring(1).toLowerCase();

    return 'XAF $formattedPrice/$formattedUnit';
  }

  // String get price {
  //   final d = listingDetail.value;
  //   if (d?.rentPrice == null) return 'N/A';
  //   return '\$${d!.rentPrice}/${d.rentPriceUnit ?? 'Month'}';
  // }

  // Formatted date
  String get availableFromFormatted {
    final raw = listingDetail.value?.availableFrom;
    if (raw == null || raw.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(raw);
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  Future<void> _fetchListingDetail(String id) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      if (token == null || token.isEmpty) return;

      String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}/$id';
      debugPrint('Fetch listing detail URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('Detail status: ${response.statusCode}');
      debugPrint('Detail body: ${response.body}');

      if (response.statusCode == 200) {
        final model = ViewListingModel.fromJson(jsonDecode(response.body));
        listingDetail.value = model.data;
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar('Error', responseData['message'] ?? 'Failed to fetch',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      debugPrint('Error fetching listing detail: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onChatInquiry(String name) {
    Get.to(() => const ChatScreen(), arguments: {'name': name, 'isOnline': true});
  }

  void onCallInquiry(String mobile) {
    Get.snackbar('Call', 'Calling $mobile', snackPosition: SnackPosition.BOTTOM);
  }

  void onShare() {}
  void onViewAllInquiries() {}
}

// class ListingDetailController extends GetxController {
//   late final ListingDetailData detail;
//
//   @override
//   void onInit() {
//     super.onInit();
//     final id = (Get.arguments is Map ? (Get.arguments as Map)['id'] : null)?.toString() ?? '1';
//     print('id===$id');
//     detail = _detailForId(id);
//     _fetchListingDetail(id);
//   }
//
//   ListingDetailData _detailForId(String id) {
//     return ListingDetailData(
//       id: id,
//       title: '2 BHK Apartment',
//       location: '75 Howard St, San Francisco',
//       price: '\$85/Month',
//       securityDeposit: 'Security Deposit : \$85',
//       statusLabel: 'Active',
//       imagePath: ProjectImages.listingDetail,
//       imageBadge: '1/12',
//       views: 45,
//       inquiries: 8,
//       favorites: 3,
//       shares: 12,
//       propertyType: '2 BHK',
//       furnishing: 'Furnished',
//       area: '1200 sq ft',
//       rentPrice: '\$85',
//       depositDetail: '\$85',
//       availableFrom: '25 May 2026',
//       amenityIcons:  [
//         ProjectImages.wifi,
//         ProjectImages.pIcon,
//         ProjectImages.acIcon,
//         ProjectImages.tvIcon,
//         ProjectImages.mask,
//         ProjectImages.other,
//       ],
//       moreAmenitiesCount: 3,
//       recentInquiries: [
//         RecentInquiryItem(
//           id: '1',
//           name: 'Tim David',
//           interestText: 'Interested in 2BHK Apartment',
//           timeAgo: '2 hours ago',
//         ),
//         RecentInquiryItem(
//           id: '2',
//           name: 'Sarah Lee',
//           interestText: 'Interested in 2BHK Apartment',
//           timeAgo: '5 hours ago',
//         ),
//       ],
//     );
//   }
//
//   void onShare() {
//     Get.snackbar('Share', 'Share listing', snackPosition: SnackPosition.BOTTOM);
//   }
//
//   void onViewAllInquiries() {
//     Get.snackbar('Inquiries', 'View all inquiries', snackPosition: SnackPosition.BOTTOM);
//   }
//
//   void onMoreAmenities() {
//     Get.snackbar('Amenities', '+${detail.moreAmenitiesCount} more amenities', snackPosition: SnackPosition.BOTTOM);
//   }
//
//   void onChatInquiry(RecentInquiryItem item) {
//     Get.to(
//       () => const ChatScreen(),
//       arguments: {'name': item.name, 'isOnline': true},
//     );
//   }
//
//   void onCallInquiry(RecentInquiryItem item) {
//     Get.snackbar('Call', 'Calling ${item.name}', snackPosition: SnackPosition.BOTTOM);
//   }
//
//   Future<void> _fetchListingDetail(String listingId) async {
//     try {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String? token = prefs.getString('token');
//
//       if (token == null || token.isEmpty) {
//         debugPrint('Token not found');
//         return;
//       }
//
//       String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}/$listingId';
//       debugPrint('Fetch listing for edit URL: $url');
//
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {
//           "Accept": "application/json",
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $token",
//         },
//       );
//
//       debugPrint('Fetch listing status: ${response.statusCode}');
//       debugPrint('Fetch listing response: ${response.body}');
//
//       if (response.statusCode == 200) {
//         final responseData = jsonDecode(response.body);
//         final listingData = responseData['data'];
//
//       } else {
//         final responseData = jsonDecode(response.body);
//         Get.snackbar(
//           'Error',
//           responseData['message'] ?? 'Failed to fetch listing details',
//           snackPosition: SnackPosition.BOTTOM,
//         );
//       }
//     } catch (e) {
//       debugPrint('Error fetching listing for edit: $e');
//       Get.snackbar(
//         'Error',
//         'Failed to load listing details',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     }
//   }
//
//
// }
