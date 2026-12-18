// controller/stripe_connect_controller.dart
import 'dart:async';
import 'dart:convert';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/app_constant.dart';

class StripeConnectController extends GetxController with WidgetsBindingObserver {
  final RxBool isLoading = false.obs;
  final RxBool detailsSubmitted = false.obs;
  final RxBool payoutsEnabled = false.obs;
  final RxBool onboardingInProgress = false.obs;

  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSub;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initDeepLinks();
    checkStripeStatus(); // app open hote hi ek baar status check kar lo
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _linkSub?.cancel();
    super.onClose();
  }

  /// Deep link listen karo (jab Stripe browser se wapas app kholega)
  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    _linkSub = _appLinks.uriLinkStream.listen((uri) {
      debugPrint("Deep link received => $uri");
      if (uri.host == 'stripe') {
        // ye return ho ya refresh, dono cases mein status check karo
        checkStripeStatus();
      }
    });
  }

  /// Fallback: agar deep link kisi wajah se miss ho jaye,
  /// jab app background se foreground mein aaye tab bhi check kar lo
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && onboardingInProgress.value) {
      checkStripeStatus();
    }
  }

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") ?? "";
  }

  /// Step 1.1: Onboarding link generate karke Stripe browser mein khol do
  Future<void> startStripeOnboarding() async {
    try {
      isLoading.value = true;
      final token = await _getToken();

      final url = AppConstant.baseUrl + AppConstant.stripeOnboard;

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("stripeOnboard status => ${response.statusCode}");
      debugPrint("stripeOnboard body => ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final stripeUrl = json['url'] ?? json['data']?['url'];

        if (stripeUrl == null) {
          _error("Stripe onboarding URL not found");
          return;
        }

        onboardingInProgress.value = true;

        final launched = await launchUrl(
          Uri.parse(stripeUrl),
          mode: LaunchMode.externalApplication, // IMPORTANT: in-app browser mat use karna
        );

        if (!launched) {
          _error("Could not open Stripe onboarding page");
        }
      } else {
        final json = jsonDecode(response.body);
        _error(json['message'] ?? "Something went wrong");
      }
    } catch (e) {
      debugPrint("startStripeOnboarding Error => $e");
      _error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Step 1.2: Stripe account status check karo
  Future<void> checkStripeStatus() async {
    try {
      isLoading.value = true;
      final token = await _getToken();

      final url = AppConstant.baseUrl + AppConstant.stripeStatus; // apna endpoint constant banao

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("stripeStatus status => ${response.statusCode}");
      debugPrint("stripeStatus body => ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final data = json['data'] ?? json;

        detailsSubmitted.value = data['details_submitted'] ?? false;
        payoutsEnabled.value = data['payouts_enabled'] ?? false;

        if (detailsSubmitted.value && payoutsEnabled.value) {
          onboardingInProgress.value = false;
          Get.snackbar(
            "Success",
            "Your Stripe account is verified. You're ready to receive payments!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      debugPrint("checkStripeStatus Error => $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _error(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}