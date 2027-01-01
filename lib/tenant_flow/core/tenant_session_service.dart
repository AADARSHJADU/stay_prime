import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TenantPendingType {
  propertyDetail,
  reserveProperty,
  landlordChat,
  landlordCall,
  saleChat,
}

class TenantPendingAction {
  TenantPendingAction({required this.type, required this.data});

  final TenantPendingType type;
  final Map<String, dynamic> data;
}

class TenantSessionService extends GetxService {
  static TenantSessionService get to => Get.find<TenantSessionService>();

  static const _loggedInKey = 'tenant_logged_in';
  static const _subscribedKey = 'tenant_has_subscription';
  static const _planKey = 'tenant_subscription_plan';

  final RxBool isLoggedIn = false.obs;
  final RxBool hasSubscription = false.obs;
  final RxString activePlanId = ''.obs;

  TenantPendingAction? _pendingAction;

  bool get hasPendingAction => _pendingAction != null;

  Future<TenantSessionService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final loggedInFlag = prefs.getBool(_loggedInKey) ?? false;
    final legacyLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final userRole = _extractUserRole(prefs.getString('user') ?? '');

    if (token.isEmpty) {
      isLoggedIn.value = false;
      hasSubscription.value = false;
      activePlanId.value = '';
      if (loggedInFlag) {
        await prefs.setBool(_loggedInKey, false);
        await prefs.setBool(_subscribedKey, false);
        await prefs.remove(_planKey);
      }
      return this;
    }

    final isTenantSession =
        loggedInFlag || (legacyLoggedIn && userRole == 'tenant');
    isLoggedIn.value = isTenantSession;
    if (isTenantSession && !loggedInFlag) {
      await prefs.setBool(_loggedInKey, true);
    }

    if (isTenantSession) {
      hasSubscription.value = prefs.getBool(_subscribedKey) ?? false;
      activePlanId.value = prefs.getString(_planKey) ?? '';
    } else {
      hasSubscription.value = false;
      activePlanId.value = '';
    }
    return this;
  }

  String _extractUserRole(String rawUser) {
    if (rawUser.isEmpty) return '';
    try {
      final decoded = jsonDecode(rawUser);
      if (decoded is Map<String, dynamic>) {
        return (decoded['role'] ?? '').toString().toLowerCase();
      }
    } catch (_) {}
    return '';
  }

  Future<void> clearSession() async {
    _pendingAction = null;
    await setLoggedIn(false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    await prefs.setBool('isLoggedIn', false);
  }

  Future<void> enterGuestBrowsing() async {
    isLoggedIn.value = false;
    hasSubscription.value = false;
    activePlanId.value = '';
    _pendingAction = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, false);
    await prefs.setBool(_subscribedKey, false);
    await prefs.remove(_planKey);
    await prefs.setString('whichLogin', '1');
  }

  Future<void> setLoggedIn(bool value) async {
    isLoggedIn.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, value);
    if (!value) {
      hasSubscription.value = false;
      activePlanId.value = '';
      await prefs.setBool(_subscribedKey, false);
      await prefs.remove(_planKey);
    }
  }

  Future<void> activateSubscription(String planId) async {
    hasSubscription.value = true;
    activePlanId.value = planId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_subscribedKey, true);
    await prefs.setString(_planKey, planId);
  }

  void setPendingAction(TenantPendingAction action) {
    _pendingAction = action;
  }

  void clearPendingAction() {
    _pendingAction = null;
  }

  TenantPendingAction? takePendingAction() {
    final action = _pendingAction;
    _pendingAction = null;
    return action;
  }
}
