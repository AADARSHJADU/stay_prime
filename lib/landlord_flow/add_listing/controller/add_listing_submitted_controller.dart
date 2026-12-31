import 'package:get/get.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_basic_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_location_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_photos_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_property_details_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_review_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_basic_screen.dart';
import 'package:stay_prime/landlord_flow/dashboard/controller/dashboard_controller.dart';
import 'package:stay_prime/landlord_flow/dashboard/screen/main_shell_screen.dart';

class AddListingSubmittedController extends GetxController {
  late final String referenceId;
  late final DateTime submittedAt;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    referenceId = args['referenceId'] as String? ?? 'REF-000000';
    submittedAt = args['submittedAt'] as DateTime? ?? DateTime.now();
  }

  String get formattedSubmittedAt {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final d = submittedAt;
    final hour = d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour);
    final amPm = d.hour >= 12 ? 'PM' : 'AM';
    final minute = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute $amPm';
  }

  void goToDashboard() {
    _applyListingToDashboard();
    clearListingFlowControllers();
    Get.offAll(() => MainShellScreen());
  }

  void _applyListingToDashboard() {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final listing = args['listing'] as Map<String, dynamic>?;
    if (listing == null) return;

    final dashboard = Get.isRegistered<DashboardController>()
        ? Get.find<DashboardController>()
        : Get.put(DashboardController(), permanent: true);
    dashboard.addListingFromSubmission(listing);
  }

  void addAnotherListing() {
    clearListingFlowControllers();
    Get.offUntil(
      GetPageRoute(page: () => AddListingBasicScreen()),
      (route) => route.isFirst,
    );
  }

  static void clearListingFlowControllers() {
    if (Get.isRegistered<AddListingReviewController>()) {
      Get.delete<AddListingReviewController>(force: true);
    }
    if (Get.isRegistered<AddListingPhotosController>()) {
      Get.delete<AddListingPhotosController>(force: true);
    }
    if (Get.isRegistered<AddListingPropertyDetailsController>()) {
      Get.delete<AddListingPropertyDetailsController>(force: true);
    }
    if (Get.isRegistered<AddListingLocationController>()) {
      Get.delete<AddListingLocationController>(force: true);
    }
    if (Get.isRegistered<AddListingBasicController>()) {
      Get.delete<AddListingBasicController>(force: true);
    }
  }
}
