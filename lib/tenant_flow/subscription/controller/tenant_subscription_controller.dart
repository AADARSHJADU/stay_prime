import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/dashboard/controller/dashboard_controller.dart';
import 'package:stay_prime/landlord_flow/listing/controller/listing_controller.dart';
import 'package:stay_prime/landlord_flow/listing/model/get_listing_model.dart'
    as landlord_listing;
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/subscription/controller/tenant_subscription_status_controller.dart';
import 'package:stay_prime/tenant_flow/subscription/screen/stripe_checkout_webview_screen.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../../utils/app_constant.dart';
import '../model/get_subscriptions_plan_model.dart';

class TenantSubscriptionController extends GetxController {
  // final RxString selectedPlanId = TenantSubscriptionPlan.packages[1].id.obs;
  // final RxBool isProcessing = false.obs;

  // List<TenantSubscriptionPlan> get plans => TenantSubscriptionPlan.packages;


  final RxInt selectedPlanId = 0.obs;
  final RxBool isProcessing = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<GetSubscriptionsPlanItems> getSubscriptionPlans = <GetSubscriptionsPlanItems>[].obs;

  final ScrollController scrollController = ScrollController();
  final RxString whichCall = ''.obs;
  final RxString targetListingId = ''.obs;
  final RxString targetListingTitle = ''.obs;
  final RxList<landlord_listing.Items> eligibleProperties =
      <landlord_listing.Items>[].obs;
  final RxBool isLoadingProperties = false.obs;

  bool get isLandlordBoost => whichCall.value.toLowerCase() == 'landlord';

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is Map) {
      whichCall.value = Get.arguments['whichCall']?.toString() ?? '';
      targetListingId.value = Get.arguments['listingId']?.toString() ?? '';
      targetListingTitle.value = Get.arguments['listingTitle']?.toString() ?? '';
    }
    debugPrint(
        "whichCall======${whichCall.value}, listingId=${targetListingId.value}");
    fetchPlans();
    if (isLandlordBoost) {
      fetchEligibleProperties();
    }
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        fetchPlans(loadMore: true);
      }
    });
  }

  Future<void> fetchEligibleProperties() async {
    try {
      isLoadingProperties.value = true;
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      if (token.isEmpty) return;

      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.landlordListings}?filter=approved&page=1&limit=100',
      );
      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      if (response.statusCode == 200) {
        final model = landlord_listing.GetListingModel.fromJson(
          jsonDecode(response.body),
        );
        final items = (model.data?.items ?? []).where((item) {
          if (item.isArchived == true) return false;
          final isSale = item.purpose == 'sale';
          if (isSale && item.saleStatus == 'sold') return false;
          if (!isSale && item.isBooked == true) return false;
          final boosted = ListingUtils.isBoostActive(
            item.isActivelyBoosted,
            item.boostExpiresAt,
          );
          return !boosted;
        }).toList();
        eligibleProperties.assignAll(items);
        if (targetListingId.value.isEmpty && items.isNotEmpty) {
          targetListingId.value = items.first.listingId ?? '';
          targetListingTitle.value = items.first.title ?? '';
        }
      }
    } catch (e) {
      debugPrint('Error fetchEligibleProperties: $e');
    } finally {
      isLoadingProperties.value = false;
    }
  }

  void selectBoostProperty(landlord_listing.Items item) {
    targetListingId.value = item.listingId ?? '';
    targetListingTitle.value = item.title ?? '';
  }


  //
  // Future<void> fetchPlans() async {
  //   isLoading.value = true;
  //   errorMessage.value = '';
  //   try {
  //     // TODO: replace with your actual API call
  //     final response = await SubscriptionApiService.getPlans();
  //     final model = GetSubscriptionsPlanModel.fromJson(response);
  //
  //     final items = model.data?.items ?? [];
  //     getSubscriptionPlans.assignAll(items);
  //
  //     if (items.isNotEmpty) {
  //       // default select karo popular / ya middle plan, warna first
  //       selectedPlanId.value = items.first.id ?? 0;
  //     }
  //   } catch (e) {
  //     errorMessage.value = 'Failed to load plans. Please try again.';
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }


  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int _currentPage = 1;
  static const int _limit = 10;

  Future<void> fetchPlans({bool loadMore = false}) async {
    debugPrint('fetchPlans');

    // Login nahi hai to API hi mat maro (token nahi hoga)
    if(whichCall.value=='landlord'){

    }else{
      if (!TenantSessionService.to.isLoggedIn.value) {
        getSubscriptionPlans.clear();
        return;
      }
    }


    // Agar already load ho rha hai to skip
    if (isLoading.value || isLoadingMore.value) return;

    if (loadMore) {
      if (!hasNextPage.value) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final page = loadMore ? _currentPage : 1;

      final String url = '${AppConstant.baseUrl}${AppConstant.getSubscriptionsPlans}'
          '?userType=${whichCall.value}&page=$page&limit=$_limit';
      debugPrint('fetchPlans URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('fetchPlans status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = GetSubscriptionsPlanModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;

        if (loadMore) {
          getSubscriptionPlans.addAll(newItems);
        } else {
          getSubscriptionPlans.assignAll(newItems);
          _currentPage = 1;
          if (newItems.isNotEmpty && selectedPlanId.value == 0) {
            selectedPlanId.value = newItems.first.id ?? 0;
          }
        }

        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) _currentPage++;

        debugPrint('fetchPlans: ${getSubscriptionPlans.length}');
      } else {
        debugPrint('Error fetchPlans : ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error fetchPlans: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  GetSubscriptionsPlanItems? get selectedPlan {
    if (getSubscriptionPlans.isEmpty) return null;
    return getSubscriptionPlans.firstWhereOrNull((plan) => plan.id == selectedPlanId.value) ??
        getSubscriptionPlans.first;
  }

  void selectPlan(int planId) => selectedPlanId.value = planId;

  String durationLabel(int? days) {
    if (days == null) return '';
    if (days % 365 == 0) return '${days ~/ 365} year${days ~/ 365 > 1 ? 's' : ''}';
    if (days % 30 == 0) return '${days ~/ 30} month${days ~/ 30 > 1 ? 's' : ''}';
    return '$days days';
  }

  String priceLabel(String? price) {
    if (price == null) return '';
    final value = double.tryParse(price) ?? 0;
    return 'XAF ${value.toStringAsFixed(2)}';
  }



  Future<bool> purchaseSubscription(int planId, String transactionId) async {
    debugPrint('purchaseSubscription===$planId');

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";
      if (token.isEmpty) {
        debugPrint("Token not found");
        Get.snackbar("Error", "Session expired, please login again",
            snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      final String url = AppConstant.baseUrl + AppConstant.purchaseSubscription;

      final Map<String, dynamic> body = {
        "planId": planId,
        "transactionId": transactionId,
        "paymentMethod": "stripe",
        if (isLandlordBoost && targetListingId.value.isNotEmpty)
          "listingId": targetListingId.value,
      };

      debugPrint("purchaseSubscription url===$url body=$body");

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      debugPrint("Status Code : ${response.statusCode}");
      debugPrint("Response : ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("Successfully purchased subscription");
        return true;
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          "Error",
          data['message'] ?? "Something went wrong",
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      debugPrint("purchaseSubscription Error: $e");
      Get.snackbar("Error", "Something went wrong",
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  Future<void> subscribe() async {
    final plan = selectedPlan;
    if (isProcessing.value || plan == null || plan.id == null) return;

    if (isLandlordBoost && targetListingId.value.isEmpty) {
      Get.snackbar(
        'Select Property',
        'Please select an eligible approved property to boost.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isProcessing.value = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      if (token.isEmpty) {
        Get.snackbar('Login Required', 'Please login to continue',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Step 1: Create Stripe Checkout Session on backend
      final intentUri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.createSubscriptionIntent}',
      );
      final intentBody = <String, dynamic>{
        'planId': plan.id,
        if (isLandlordBoost && targetListingId.value.isNotEmpty)
          'listingId': targetListingId.value,
      };

      final intentResponse = await http.post(
        intentUri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(intentBody),
      );

      final intentDecoded = jsonDecode(intentResponse.body);
      if (intentResponse.statusCode != 200 &&
          intentResponse.statusCode != 201) {
        Get.snackbar(
          'Error',
          intentDecoded['message']?.toString() ?? 'Unable to initiate payment',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final String? checkoutUrl =
          intentDecoded['data']?['checkoutUrl']?.toString();
      if (checkoutUrl == null || checkoutUrl.isEmpty) {
        Get.snackbar('Error', 'Checkout URL not received from server',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Step 2: Open Stripe Checkout in WebView and capture session_id on redirect
      final String? sessionId = await Get.to<String?>(
        () => StripeCheckoutWebViewScreen(
          checkoutUrl: checkoutUrl,
          title: isLandlordBoost ? 'Boost Property' : 'Subscription Checkout',
        ),
      );

      if (sessionId == null || sessionId.isEmpty) {
        Get.snackbar('Cancelled', 'Payment was cancelled',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Step 3: Verify & activate purchase on backend
      final bool purchased = await purchaseSubscription(
        plan.id!,
        sessionId,
      );

      if (!purchased) return;

      if (isLandlordBoost) {
        if (Get.isRegistered<ListingController>()) {
          Get.find<ListingController>().fetchListings();
        }
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().fetchListings();
        }
        if (Get.isRegistered<TenantSubscriptionStatusController>()) {
          Get.find<TenantSubscriptionStatusController>().fetchAll();
        }
        Get.back(result: true);
        Get.snackbar(
          'Boost Activated',
          'Your property boost is now active and will appear first in results.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.back(result: true);
        Get.snackbar(
          'Subscribed',
          'You can now message landlords and sellers directly.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await TenantSessionService.to
            .activateSubscription(plan.id.toString());
        await TenantAccessGuard.resumePendingAction();
      }
    } catch (e) {
      debugPrint("subscribe Error: $e");
      Get.snackbar("Error", "Something went wrong",
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  /*Future<void> subscribe(String planId) async {
    final plan = selectedPlan;
    if (isProcessing.value || plan == null) return;
    isProcessing.value = true;

    try {
      // TODO: replace with your actual subscribe API call if needed
      await TenantSessionService.to.activateSubscription(plan.id.toString());

      Get.back();
      Get.snackbar(
        'Subscribed',
        'You can now message landlords and view contact details.',
        snackPosition: SnackPosition.BOTTOM,
      );

      await TenantAccessGuard.resumePendingAction();
    } finally {
      isProcessing.value = false;
    }
  }*/



  // TenantSubscriptionPlan get selectedPlan => plans.firstWhere(
  //       (plan) => plan.id == selectedPlanId.value,
  //       orElse: () => plans.first,
  //     );
  //
  // void selectPlan(String planId) => selectedPlanId.value = planId;
  //
  // Future<void> subscribe() async {
  //   if (isProcessing.value) return;
  //   isProcessing.value = true;
  //
  //   await Future.delayed(const Duration(seconds: 1));
  //   await TenantSessionService.to.activateSubscription(selectedPlan.id);
  //   isProcessing.value = false;
  //
  //   Get.back();
  //   Get.snackbar(
  //     'Subscribed',
  //     'You can now message landlords and view contact details.',
  //     snackPosition: SnackPosition.BOTTOM,
  //   );
  //
  //   await TenantAccessGuard.resumePendingAction();
  // }
}
