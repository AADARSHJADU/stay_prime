import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/subscription/model/tenant_subscription_plan.dart';

import '../../../socket_service/stripe_service.dart';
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

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      whichCall.value = Get.arguments['whichCall'] ?? '';
    }
    debugPrint("whichCall======${whichCall.value}");
    fetchPlans();
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        fetchPlans(loadMore: true);
      }
    });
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



  Future<bool> purchaseSubscription(String planId, String transactionId) async {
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
      };

      debugPrint("purchaseSubscription url===$url");

      final response = await http.post(
        Uri.parse(url),
        headers: {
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
        // await TenantSessionService.to.activateSubscription(planId.toString());
        // await TenantAccessGuard.resumePendingAction();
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
    if (isProcessing.value || plan == null) return;
    isProcessing.value = true;

    try {
      final double priceValue = double.tryParse(plan.price ?? '0') ?? 0;
      final int amountInCents = (priceValue * 100).toInt();
      const String currency = "usd";

      // Step 1: Create payment intent (ideally this call happens on your backend)
      final paymentIntentResponse = await StripeService.createPaymentIntent(
        amount: amountInCents.toString(),
        currency: currency,
      );

      final String? clientSecret = paymentIntentResponse['client_secret'];
      if (clientSecret == null || clientSecret.isEmpty) {
        debugPrint("subscribe: No client secret received");
        Get.snackbar("Error", "Unable to start payment",
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Step 2: Show Stripe payment sheet
      final result = await StripeService.processPayment(
        clientSecret: clientSecret,
        amount: priceValue,
        currency: currency,
      );

      if (result == null || result['success'] != true) {
        debugPrint("Payment Failed");
        Get.snackbar("Payment Failed", "Please try again",
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Step 3: Get transaction id (Stripe PaymentIntent id)
      final String? transactionId = result['paymentIntentId'] as String?;
      if (transactionId == null || transactionId.isEmpty) {
        debugPrint("subscribe: No transactionId found in payment result");
        Get.snackbar("Error", "Payment succeeded but transaction id missing",
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Step 4: Confirm subscription on your backend
      final bool purchased = await purchaseSubscription(
        plan.id.toString(),
        transactionId,
      );

      if (!purchased) return;

      Get.back();
      if(whichCall.value=='landlord'){

      }else{
        Get.snackbar(
          'Subscribed',
          'You can now message landlords and view contact details.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }


      await TenantSessionService.to.activateSubscription(selectedPlanId.toString());
      await TenantAccessGuard.resumePendingAction();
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
