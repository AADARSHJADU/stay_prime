import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/model/get_tenant_booking_model.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/controller/tenant_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/screen/tenant_bottom_nav_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/app_constant.dart';
import '../../inquiry_chat/screen/inquiry_chat_screen.dart';
import '../../property/model/tenant_listing_detail_model.dart';
import '../model/get_tenant_booking_detail_model.dart';

class TenantBookingConfirmedController extends GetxController {
  late TenantBookingArgs booking;

  String get bookingIdDisplay =>
      booking.bookingId ?? 'HL-2026-05-26-00123';
  final RxBool isLoading = false.obs;
  final Rxn<GetTenantBookingDetailDataModel> listingDetail = Rxn<GetTenantBookingDetailDataModel>();

  @override
  void onInit() {
    super.onInit();
    booking = TenantBookingArgs.fromMap(Get.arguments as Map<String, dynamic>? ?? {});
    fetchListingDetail(booking.listingId);
  }

  void goToMessage() async{
    print( listingDetail.value?.images![0].imageUrl);
    await TenantAccessGuard.openLandlordChat({
      'whichCall': 'enquiry',
      'enquiryId': listingDetail.value?.enquiryId??0,
      'listingId': listingDetail.value!.listingId.toString(),
      'name': listingDetail.value!.owner!.name,
      'propertyTitle': listingDetail.value?.title??'',
      'address':listingDetail.value?.address1??'',
      'imageAsset': listingDetail.value?.images![0].imageUrl??'',
      'avatar':listingDetail.value!.owner!.profilePicUrl,
      'checkIn': '',
      'checkOut': '',
      'isOnline': false,
      'userId': listingDetail.value?.owner?.id??0,
    });
   /* Get.to(
          () => InquiryChatScreen(),
      arguments: {
        'listingId': listingDetail.value!.listingId.toString(),
        'name': listingDetail.value!.owner!.name,
        'avatar': listingDetail.value!.owner!.profilePicUrl,
        'propertyTitle': listingDetail.value?.title??'',
        'address': listingDetail.value?.address1??'',
        'imageAsset': listingDetail.value?.images![0].imageUrl??'',
        'checkIn': '',
        'whichCall':  'enquiry',
        'isOnline': false,
        'userId': listingDetail.value?.owner?.id??0,
        "enquiryId":listingDetail.value?.enquiryId??0
        // 'enquiryId': '1',
      },
    );*/
    // TenantAccessGuard.openLandlordChat({
    //   'name': booking.landlordName,
    //   'propertyTitle': booking.title,
    //   'address': booking.address,
    //   'imageAsset': booking.imageAsset,
    //   'checkIn': booking.checkInLabel,
    //   'checkOut': booking.checkOutLabel,
    //   'isOnline': true,
    // });
  }

  Future<void> callNumber(String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    print('cleanedNumber == $cleanedNumber');

    final Uri uri = Uri.parse('tel:$cleanedNumber');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      print('Error');
      // Get.snackbar(
      //   'Error',
      //   'Could not launch dialer',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    }
  }



  TenantStayTypeFilter? _resolveConfirmedStayFilter() {
    final rawStay =
        (booking.stayType ?? listingDetail.value?.stayType ?? '').toLowerCase();
    final idUpper = (booking.bookingId ?? '').toUpperCase();
    if (rawStay == 'long_stay' || idUpper.startsWith('LSB-')) {
      return TenantStayTypeFilter.longStay;
    }
    if (rawStay == 'short_stay' || idUpper.startsWith('BKG-')) {
      return TenantStayTypeFilter.shortStay;
    }
    return null;
  }

  void viewMyBookings() {
    final targetStay = _resolveConfirmedStayFilter();
    if (Get.isRegistered<TenantBottomController>()) {
      if (targetStay != null && Get.isRegistered<BookingBottomController>()) {
        Get.find<BookingBottomController>()
            .selectStayType(targetStay, forceFetch: true);
      }
      Get.find<TenantBottomController>()
          .changeTab(TenantAccessGuard.bookingTabIndex);
      Get.until((route) => route.isFirst);
      return;
    }
    Get.offAll(() => TenantBottomNavScreen());
    if (targetStay != null && Get.isRegistered<BookingBottomController>()) {
      Get.find<BookingBottomController>()
          .selectStayType(targetStay, forceFetch: true);
    }
    if (Get.isRegistered<TenantBottomController>()) {
      Get.find<TenantBottomController>()
          .changeTab(TenantAccessGuard.bookingTabIndex);
    }
  }

  Future<void> fetchListingDetail(String listingId ) async {

    isLoading.value = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final url =
          "${AppConstant.baseUrl}${AppConstant.getBookingDetail}$listingId";

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("Status: ${response.statusCode}");
      debugPrint("url: $url");

      if (response.statusCode == 200) {
        final model =
        GetTenantBookingDetailModel.fromJson(jsonDecode(response.body));
        debugPrint("model: $model");

        listingDetail.value = model.data!;

        debugPrint("response: ${listingDetail.value}");
        // debugPrint("stayType: ${listingDetail.value?.stayType.toString()}");
        // debugPrint("enquiryId: ${model.data!.enquiryId.toString()}");
      } else {
        debugPrint("Error: ${response.body}");
      }
    } catch (e) {
      debugPrint("Detail API error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
