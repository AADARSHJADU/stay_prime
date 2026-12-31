import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_submitted_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_basic_screen.dart';
import 'package:stay_prime/landlord_flow/dashboard/model/landlord_overview_model.dart';
import 'package:stay_prime/landlord_flow/profile/help_support/screen/help_support_screen.dart';

import '../../../common/screen/notification_screen.dart';
import '../../../utils/app_constant.dart';
import '../../listing/model/get_listing_model.dart';

class DashboardListingItem {
  DashboardListingItem({
    required this.id,
    required this.title,
    required this.location,
    required this.propertyType,
    required this.area,
    required this.rent,
    required this.submittedOn,
    this.imagePath,
    this.statusLabel = 'Under Review',
  });

  final String id;
  final String title;
  final String location;
  final String propertyType;
  final String area;
  final String rent;
  final String submittedOn;
  final String? imagePath;
  final String statusLabel;
}

class DashboardController extends GetxController {
  final String userName = 'Steve Autin';
  final RxInt notificationCount = 3.obs;
  final RxInt inquiriesCount = 0.obs;
  final RxInt profileViews = 0.obs;
  final RxInt totalListings = 0.obs;
  final RxInt rentListings = 0.obs;
  final RxInt saleListings = 0.obs;
  final RxBool isLoading = false.obs;

  final RxList<DashboardListingItem> myListings = <DashboardListingItem>[].obs;

  bool get hasListings => myListings.isNotEmpty;

  // int get totalListings => myListings.length;

  void onAddNewListing() {
    AddListingSubmittedController.clearListingFlowControllers();
    Get.to(() => AddListingBasicScreen());
  }

  void onContactSupport() {
    Get.to(()=> HelpSupportScreen());
  }

  void onNotifications() {
    Get.to(()=> NotificationScreen());
  }

  void addListingFromSubmission(Map<String, dynamic> data) {
    final item = DashboardListingItem(
      id: data['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: data['title'] as String? ?? '2 BHK Apartment',
      location: data['location'] as String? ?? '75 Howard St, San Francisco',
      propertyType: data['propertyType'] as String? ?? '2 BHK',
      area: data['area'] as String? ?? '1200 sq ft',
      rent: data['rent'] as String? ?? 'XAF 85',
      submittedOn: data['submittedOn'] as String? ?? '25 May 2024',
      imagePath: data['imagePath'] as String?,
      statusLabel: data['statusLabel'] as String? ?? 'Under Review',
    );
    myListings.add(item);
  }


  @override
  void onInit() {
    super.onInit();
    fetchListings();
    fetchLandlordOverview();
  }

  final RxList<Items> getListingList = <Items>[].obs;

  Future<void> fetchListings() async {
    debugPrint('landlordListings');
    isLoading.value = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        debugPrint('Token not found');
        return;
      }
      String filter='';

      String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}'
          '?sort=newest&page=1&limit=1';
      if (filter.isNotEmpty) url += '&filter=$filter';

      debugPrint('token: $token');
      debugPrint('getLandlordListings Fetch listing for edit URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('Fetch listing status: ${response.statusCode}');
      debugPrint('Fetch listing response: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final model = GetListingModel.fromJson(jsonDecode(response.body));

        getListingList.value = model.data!.items ?? [];
        debugPrint('getListingList: ${getListingList.length}');
      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('Error fetching listing for edit: ${responseData['message']}');
      }
    } catch (e) {
      debugPrint('Error fetching listing for edit: $e');
      // Get.snackbar(
      //   'Error',
      //   'Failed to load listing details',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    }finally{
      isLoading.value = false;
    }
  }

  Future<void> fetchLandlordOverview() async {
    debugPrint('fetchLandlordOverview');
    isLoading.value = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        debugPrint('Token not found');
        return;
      }


      String url = '${AppConstant.baseUrl}${AppConstant.landlordOverview}';


      debugPrint('Fetch listing for edit URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('Fetch fetchLandlordOverview: ${response.statusCode}');
      debugPrint('Fetch fetchLandlordOverview: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final model = LandlordOverviewModel.fromJson(jsonDecode(response.body));

        totalListings.value = model.data!.totalListings ?? 0;
        inquiriesCount.value = model.data!.totalEnquiries ?? 0;
        profileViews.value = model.data!.profileVisits ?? 0;
        rentListings.value = model.data!.rentListings ?? 0;
        saleListings.value = model.data!.saleListings ?? 0;
        debugPrint('Fetch fetchLandlordOverview: ${response.body}');

      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('Error fetchLandlordOverview edit: ${responseData['message']}');
      }
    } catch (e) {
      debugPrint('Error fetchLandlordOverview: $e');
    }finally{
      isLoading.value = false;
    }
  }

}
