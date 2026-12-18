import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferences;
import 'package:stay_prime/landlord_flow/profile/model/get_notification_toggle_model.dart';

import '../../../utils/app_constant.dart';

class ProfileNotificationController extends GetxController {
  final RxBool latestUpdates = false.obs;
  final RxBool futureOffers = false.obs;
  final RxBool reviews = false.obs;

  void toggleLatestUpdates(bool value) {
    notificationToggleUpdate('latestUpdates');
  }

  /*latestUpdates.value = value;*/
  void toggleFutureOffers(bool value) {
    notificationToggleUpdate('futureOffers');
  } /*futureOffers.value = value;*/

  void toggleReviews(bool value) {
    notificationToggleUpdate('reviews');
  } /*reviews.value = value;*/

  @override
  void onInit() {
    super.onInit();
    getNotificationToggle();
  }

  Future<void> getNotificationToggle() async {
    debugPrint("getNotificationToggle");
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";

      String url = AppConstant.baseUrl + AppConstant.getNotificationToggle;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      debugPrint("url===$url");
      debugPrint(response.body);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        GetNotificationToggleModel model = GetNotificationToggleModel.fromJson(
          jsonData,
        );
        latestUpdates.value = model.data?.latestUpdates == true;

        futureOffers.value = model.data?.futureOffers == true;

        reviews.value = model.data?.reviews == true;
      } else {
        Get.snackbar("Error", "Failed to load support details");
      }
    } catch (e) {
      debugPrint("Support Contact Error => $e");
    } finally {}
  }

  Future<void> notificationToggleUpdate(String name) async {
    debugPrint("notificationToggleUpdate");

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";

      String url = AppConstant.baseUrl + AppConstant.notificationToggleUpdate;

      final response = await http.patch(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"settingKey": name}),
      );

      debugPrint("url===$url");
      debugPrint(response.body);

      if (response.statusCode == 200) {
        // refresh from server (authoritative state)
        getNotificationToggle();
      } else {
        Get.snackbar("Error", "Failed to update notification setting");
      }
    } catch (e) {
      debugPrint("notificationToggleUpdate Error => $e");
    }
  }
}
