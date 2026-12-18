import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../tenant_flow/saved_booking/controller/save_booking_list_controller.dart';

class AppColor{
  static Color primaryColor = Color(0xff2563EB);
  static Color blackColor = Color(0xff000000);
  static Color textColor = Color(0xff111827);
  static Color greyColor = Color(0xffC4C4C4);
  static Color whiteColor = Colors.white;
  static Color textColorEmail = Color(0xff14304A);

}

// bool isListingFavorited(String listingId) {
//   if (!Get.isRegistered<SaveBookingListController>()) return false;
//   final wishlistController = Get.find<SaveBookingListController>();
//   return wishlistController.wishlistItemsApi
//       .any((e) => e.listingId.toString() == listingId);
// }