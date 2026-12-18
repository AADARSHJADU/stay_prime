import 'package:get/get.dart';

class ProfileNotificationController extends GetxController {
  final RxBool latestUpdates = false.obs;
  final RxBool futureOffers = false.obs;
  final RxBool reviews = false.obs;

  void toggleLatestUpdates(bool value) => latestUpdates.value = value;
  void toggleFutureOffers(bool value) => futureOffers.value = value;
  void toggleReviews(bool value) => reviews.value = value;
}
