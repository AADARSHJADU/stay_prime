import 'package:get/get.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';

class TenantBottomController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    if (index == TenantAccessGuard.profileTabIndex &&
        !TenantSessionService.to.isLoggedIn.value) {
      TenantAccessGuard.promptLoginForProfile().then((loggedIn) {
        if (loggedIn && TenantSessionService.to.isLoggedIn.value) {
          currentIndex.value = TenantAccessGuard.profileTabIndex;
        }
      });
      return;
    }
    if (index == TenantAccessGuard.chatTabIndex &&
        !TenantSessionService.to.isLoggedIn.value) {
      TenantAccessGuard.promptLoginForProfile().then((loggedIn) {
        if (loggedIn && TenantSessionService.to.isLoggedIn.value) {
          currentIndex.value = TenantAccessGuard.chatTabIndex;
        }
      });
      return;
    }
    if (index == TenantAccessGuard.bookingTabIndex &&
        !TenantSessionService.to.isLoggedIn.value) {
      TenantAccessGuard.promptLoginForProfile().then((loggedIn) {
        if (loggedIn && TenantSessionService.to.isLoggedIn.value) {
          currentIndex.value = TenantAccessGuard.bookingTabIndex;
        }
      });
      return;
    }
    currentIndex.value = index;
  }
}
