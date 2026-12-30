import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stay_prime/tenant_flow/subscription/model/active_boost_model.dart';

import '../../../utils/app_constant.dart';
import '../model/get_active_subcription_model.dart';
import '../model/subscription_history_modek.dart' as history;

class TenantSubscriptionStatusController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isHistoryLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isLandlordMode = false.obs;

  // ---- Active boosts state (landlord) ----
  final RxList<ActiveBoostModel> activeBoosts = <ActiveBoostModel>[].obs;

  // ---- Active subscription state ----
  final RxBool hasActiveSubscription = false.obs;
  final Rx<GetActiveSubscriptionDataModel?> activeSubscription =
  Rx<GetActiveSubscriptionDataModel?>(null);

  String get planName => activeSubscription.value?.plan?.name ?? '';
  String get planDesc => activeSubscription.value?.plan?.description ?? '';
  String get planPrice => activeSubscription.value?.plan?.price ?? '';
  int get planDuration => activeSubscription.value?.plan?.durationDays ?? 0;
  String get planStatus => activeSubscription.value?.status ?? '';
  String get startDate => activeSubscription.value?.startDate ?? '';
  String get endDate => activeSubscription.value?.endDate ?? '';

  // ---- History state ----
  final RxList<history.GetSubscriptionHistoryDataModel> historyItems =
      <history.GetSubscriptionHistoryDataModel>[].obs;
  final Rx<history.Pagination?> historyPagination = Rx<history.Pagination?>(null);

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is Map && Get.arguments['isLandlord'] == true) {
      isLandlordMode.value = true;
    }
    fetchAll();
  }

  Future<void> fetchAll() async {
    await Future.wait([
      if (isLandlordMode.value) getActiveBoosts() else getActiveSubscription(),
      getSubscriptionHistory(),
    ]);
  }

  Future<void> getActiveBoosts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final token = await _getToken();
      if (token == null) return;

      final url = '${AppConstant.baseUrl}${AppConstant.activeBoosts}';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final list = body['data'];
        if (list is List) {
          activeBoosts.assignAll(
            list.map((e) => ActiveBoostModel.fromJson(e)).toList(),
          );
        } else {
          activeBoosts.clear();
        }
      }
    } catch (e) {
      debugPrint("Error getActiveBoosts: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      debugPrint('Token not found');
      return null;
    }
    return token;
  }

  Future<void> getActiveSubscription() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final token = await _getToken();
      if (token == null) {
        isLoading.value = false;
        return;
      }

      final String url = AppConstant.baseUrl + AppConstant.activeSubscription;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("getActiveSubscription URL: $url");
      debugPrint("getActiveSubscription Response: ${response.body}");

      if (response.statusCode == 200) {
        final model = GetActiveSubscriptionModel.fromJson(jsonDecode(response.body));

        if (model.data != null) {
          activeSubscription.value = model.data;
          hasActiveSubscription.value = true;
        } else {
          activeSubscription.value = null;
          hasActiveSubscription.value = false;
        }
      } else if (response.statusCode == 404) {
        // no active subscription — not really an "error"
        activeSubscription.value = null;
        hasActiveSubscription.value = false;
      } else {
        final responseData = jsonDecode(response.body);
        errorMessage.value = responseData['message'] ?? 'Failed to load subscription';
        debugPrint('getActiveSubscription Error: ${responseData['message']}');
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong';
      debugPrint("Error getActiveSubscription: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getSubscriptionHistory({int page = 1}) async {
    try {
      isHistoryLoading.value = true;

      final token = await _getToken();
      if (token == null) {
        isHistoryLoading.value = false;
        return;
      }

      final String url =
          '${AppConstant.baseUrl}${AppConstant.subscriptionHistory}?page=$page';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("getSubscriptionHistory URL: $url");
      debugPrint("getSubscriptionHistory Response: ${response.body}");

      if (response.statusCode == 200) {
        final model =
        history.GetSubscriptionHistoryModel.fromJson(jsonDecode(response.body));

        historyItems.assignAll(model.data?.items ?? []);
        historyPagination.value = model.data?.pagination;
      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('getSubscriptionHistory Error: ${responseData['message']}');
        Get.snackbar('Error', responseData['message'] ?? 'Failed to load history',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      debugPrint("Error getSubscriptionHistory: $e");
    } finally {
      isHistoryLoading.value = false;
    }
  }

  Future<void> refresh() => fetchAll();
}