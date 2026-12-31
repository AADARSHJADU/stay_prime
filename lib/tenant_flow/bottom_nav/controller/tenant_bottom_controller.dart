import 'package:get/get.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/saved_booking/controller/save_booking_list_controller.dart';

class TenantBottomController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void _refreshBookingsIfRegistered() {
    if (Get.isRegistered<BookingBottomController>()) {
      Get.find<BookingBottomController>().getTenantBookings();
    }
  }

  void _refreshWishlistIfRegistered() {
    if (Get.isRegistered<SaveBookingListController>()) {
      Get.find<SaveBookingListController>().getWishListApi();
    }
  }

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
    if (index == TenantAccessGuard.bookingTabIndex) {
      if (!TenantSessionService.to.isLoggedIn.value) {
        TenantAccessGuard.promptLoginForProfile().then((loggedIn) {
          if (loggedIn && TenantSessionService.to.isLoggedIn.value) {
            currentIndex.value = TenantAccessGuard.bookingTabIndex;
            _refreshBookingsIfRegistered();
          }
        });
        return;
      }
      currentIndex.value = TenantAccessGuard.bookingTabIndex;
      _refreshBookingsIfRegistered();
      return;
    }
    if (index == TenantAccessGuard.savedTabIndex) {
      currentIndex.value = TenantAccessGuard.savedTabIndex;
      if (TenantSessionService.to.isLoggedIn.value) {
        _refreshWishlistIfRegistered();
      }
      return;
    }
    currentIndex.value = index;
  }
}
