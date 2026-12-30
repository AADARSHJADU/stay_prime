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
    isLoggedIn.value = prefs.getBool(_loggedInKey) ?? false;
    hasSubscription.value = prefs.getBool(_subscribedKey) ?? false;
    activePlanId.value = prefs.getString(_planKey) ?? '';
    return this;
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
