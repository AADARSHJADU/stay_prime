import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/screens/login_screen.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/chat/screen/tenant_landlord_chat_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_home_controller.dart';
import 'package:stay_prime/tenant_flow/property/controller/tenant_property_detail_controller.dart';
import 'package:stay_prime/tenant_flow/booking/screen/tenant_confirm_pay_screen.dart';
import 'package:stay_prime/tenant_flow/property/screen/tenant_property_detail_screen.dart';
import 'package:stay_prime/tenant_flow/subscription/screen/tenant_subscription_screen.dart';
import 'package:stay_prime/tenant_flow/widgets/tenant_login_required_dialog.dart';
import 'package:stay_prime/utils/app_constant.dart';

class TenantAccessGuard {
  static TenantSessionService get _session => TenantSessionService.to;

  static const int profileTabIndex = 4;
  static const int savedTabIndex = 3;
  static const int chatTabIndex = 2;
  static const int bookingTabIndex = 1;

  static Map<String, dynamic> propertyArgsFromItem(TenantPropertyItem item) {
    return {
      'id': item.id,
      'title': '${item.bhk} Apartment in ${item.city.split(',').first}',
      'price': item.price.replaceAll('/Month', ''),
      'address': item.address,
      'rating': item.rating,
      'reviewCount': item.reviewCount,
      'beds': '${item.bhk.replaceAll(' BHK', '')} Bed',
      'baths': item.baths,
      'sqft': '250 Sqft',
      'furnished': item.furnished,
      'imageAsset': item.imageAsset,
      'isFavorite': item.isFavorite.value,
    };
  }

  static Future<bool> _ensureLoggedIn({
    required String message,
    TenantPendingAction? pending,
  }) async {
    if (_session.isLoggedIn.value) return true;

    if (pending != null) {
      _session.setPendingAction(pending);
    }

    final wantsLogin = await TenantLoginRequiredDialog.show(
      message: message,
    );
    if (!wantsLogin) {
      _session.clearPendingAction();
      return false;
    }

    await Get.to(
      () => LoginScreen(),
      arguments: {'whichLogin': '1'},
    );

    if (!_session.isLoggedIn.value) {
      _session.clearPendingAction();
      return false;
    }

    return true;
  }

  static Future<bool> promptLoginForProfile() {
    return _ensureLoggedIn(
      message: 'Login to access your profile, manage bookings, and saved properties.',
    );
  }

  static void openPropertyDetail(Map<String, dynamic> args) {
    _navigateToPropertyDetail(args);
  }
  static void openPropertyDetailNew(String listingId) {
    _navigateToPropertyDetailNew(listingId);
  }

  static void openPropertyFromItem(TenantPropertyItem item) {
    openPropertyDetail(propertyArgsFromItem(item));
  }
  
 static void openPropertyFromItemNew(String listingId) {
   openPropertyDetailNew(listingId);
  }

  static Future<void> openReserveFlow(Map<String, dynamic> args) async {
    if (_session.isLoggedIn.value) {
      _navigateToConfirmPay(args);
      return;
    }

    await _ensureLoggedIn(
      message:
          'Login to reserve this property and complete your booking.',
      pending: TenantPendingAction(
        type: TenantPendingType.reserveProperty,
        data: args,
      ),
    );
  }

  static Future<void> openReserveFlowNew(Map<String, dynamic> args) async {
    print('(_session.isLoggedIn.value===${_session.isLoggedIn.value}');
    if (_session.isLoggedIn.value) {
      _navigateToConfirmPayNew(args);
      return;
    }

    await _ensureLoggedIn(
      message:
          'Login to reserve this property and complete your booking.',
      pending: TenantPendingAction(
        type: TenantPendingType.reserveProperty,
        data: args,
      ),
    );
  }

  static Future<void> openLandlordChat(Map<String, dynamic> args) async {
    if (!_session.isLoggedIn.value) {
      await _ensureLoggedIn(
        message:
            'Login to message landlords and get updates about your stay.',
        pending: TenantPendingAction(
          type: TenantPendingType.landlordChat,
          data: args,
        ),
      );
      return;
    }

    if (!_session.hasSubscription.value) {
      _session.setPendingAction(
        TenantPendingAction(type: TenantPendingType.landlordChat, data: args),
      );
      await Get.to(() => TenantSubscriptionScreen(),arguments: {
      'whichCall': 'tenant',
      },);
      if (!_session.hasSubscription.value) {
        _session.clearPendingAction();
      }
      return;
    }

   await _openChat(args);
  }

  /// Opens or resumes a sale property conversation via `POST /enquiries/sale`.
  /// Requires login and an active buyer/tenant subscription.
  static Future<void> openSaleChat(Map<String, dynamic> args) async {
    if (!_session.isLoggedIn.value) {
      await _ensureLoggedIn(
        message: 'Login to chat with the property seller.',
        pending: TenantPendingAction(
          type: TenantPendingType.saleChat,
          data: args,
        ),
      );
      return;
    }

    final hasSub = await _checkHasActiveSubscription();
    if (!hasSub) {
      _session.setPendingAction(
        TenantPendingAction(type: TenantPendingType.saleChat, data: args),
      );
      await Get.to(
        () => TenantSubscriptionScreen(),
        arguments: {'whichCall': 'tenant'},
      );
      if (!_session.hasSubscription.value) {
        _session.clearPendingAction();
      }
      return;
    }

    await _launchSaleConversation(args);
  }

  static Future<bool> _checkHasActiveSubscription() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      if (token.isEmpty) return false;

      final uri = Uri.parse('${AppConstant.baseUrl}${AppConstant.activeSubscription}');
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final data = decoded['data'];
        final active = data != null &&
            (data['status']?.toString().toLowerCase() == 'active');
        if (active) {
          await _session.activateSubscription(
            data['planId']?.toString() ?? '0',
          );
          return true;
        }
      }
    } catch (_) {}
    return _session.hasSubscription.value;
  }

  static Future<void> _launchSaleConversation(Map<String, dynamic> args) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final listingId = args['listingId']?.toString() ?? '';
      if (token.isEmpty || listingId.isEmpty) return;

      final uri = Uri.parse('${AppConstant.baseUrl}${AppConstant.saleEnquiry}');
      final response = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'listingId': listingId}),
      );

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final enquiryId = decoded['data']?['enquiryId']?.toString() ?? '';
        if (enquiryId.isNotEmpty) {
          await _openChat({
            ...args,
            'enquiryId': enquiryId,
            'purpose': 'sale',
          });
        }
      } else if (response.statusCode == 403) {
        await Get.to(
          () => TenantSubscriptionScreen(),
          arguments: {'whichCall': 'tenant'},
        );
      } else {
        Get.snackbar(
          'Unable to Start Chat',
          decoded['message']?.toString() ?? 'Could not open seller conversation',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not open seller conversation',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  static Future<void> openLandlordCall({Map<String, dynamic>? context}) async {
    final data = context ?? <String, dynamic>{};

    if (!_session.isLoggedIn.value) {
      await _ensureLoggedIn(
        message: 'Login to access landlord contact details.',
        pending: TenantPendingAction(
          type: TenantPendingType.landlordCall,
          data: data,
        ),
      );
      return;
    }

    if (!_session.hasSubscription.value) {
      _session.setPendingAction(
        TenantPendingAction(type: TenantPendingType.landlordCall, data: data),
      );
      await Get.to(() => TenantSubscriptionScreen(),arguments: {
        'whichCall': 'tenant',
      },);
      if (!_session.hasSubscription.value) {
        _session.clearPendingAction();
      }
      return;
    }

    final name = data['name'] as String? ?? 'landlord';
    Get.snackbar(
      'Call',
      'Calling $name...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  static Future<void> resumePendingAction() async {

    final action = _session.takePendingAction();
    if (action == null) return;

    switch (action.type) {
      case TenantPendingType.propertyDetail:
        _navigateToPropertyDetail(action.data);
        break;
      case TenantPendingType.reserveProperty:
        _navigateToConfirmPay(action.data);
        break;
      case TenantPendingType.landlordChat:
        if (!_session.hasSubscription.value) {
          _session.setPendingAction(action);
          await Get.to(() => TenantSubscriptionScreen(),arguments: {
            'whichCall': 'tenant',
          },);
        } else {
          _openChat(action.data);
        }
        break;
      case TenantPendingType.landlordCall:
        if (!_session.hasSubscription.value) {
          _session.setPendingAction(action);
          await Get.to(() => TenantSubscriptionScreen(),arguments: {
            'whichCall': 'tenant',
          },);
        } else {
          final name = action.data['name'] as String? ?? 'landlord';
          Get.snackbar(
            'Call',
            'Calling $name...',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
        break;
      case TenantPendingType.saleChat:
        final hasSub = await _checkHasActiveSubscription();
        if (!hasSub) {
          _session.setPendingAction(action);
          await Get.to(
            () => TenantSubscriptionScreen(),
            arguments: {'whichCall': 'tenant'},
          );
        } else {
          await _launchSaleConversation(action.data);
        }
        break;
    }
  }

  static void _navigateToPropertyDetail(Map<String, dynamic> args) {
    if (Get.isRegistered<TenantPropertyDetailController>()) {
      Get.delete<TenantPropertyDetailController>();
    }
    Get.to(() => TenantPropertyDetailScreen(), arguments: args);
  }
  
  static void _navigateToPropertyDetailNew(String listingId) {
    if (Get.isRegistered<TenantPropertyDetailController>()) {
      Get.delete<TenantPropertyDetailController>();
    }
    Get.to(() => TenantPropertyDetailScreen(), arguments: listingId);
  }
 
  static Future<void> _openChat(Map<String, dynamic> args)async {
    await   Get.to(() => const TenantLandlordChatScreen(), arguments: args);
  }

  static void _navigateToConfirmPay(Map<String, dynamic> args) {
    Get.to(() => TenantConfirmPayScreen(), arguments: args);
  }

  static void _navigateToConfirmPayNew([Map<String, dynamic>? args]) {
    Get.to(() => TenantConfirmPayScreen(), arguments: args);
  }
}
