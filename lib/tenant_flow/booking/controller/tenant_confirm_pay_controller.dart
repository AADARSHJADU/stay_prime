import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/booking/screen/tenant_payment_method_screen.dart';
import 'package:stay_prime/tenant_flow/chat/screen/tenant_landlord_chat_screen.dart';

import '../../../utils/app_color.dart';
import '../../../utils/app_constant.dart';
import '../model/get_tenant_booking_detail_model.dart';

class TenantConfirmPayController extends GetxController {
  final RxBool agreedToTerms = false.obs;
  final RxBool showCheckInCalendar = false.obs;
  final RxBool showCheckOutCalendar = false.obs;
  final RxBool isBookingLoading = false.obs;

  final Rx<DateTime> checkInMonth = DateTime.now().obs;
  final Rx<DateTime> checkOutMonth = DateTime.now().obs;
  final Rx<DateTime?> checkInDate = DateTime.now().obs;
  final Rx<DateTime?> checkOutDate = DateTime.now().obs;

  String title = '';
  String moveInDate = '';
  String stayType = '';
  String leaseType = '';
  late final String address;
  late final String beds;
  late final String baths;
  late final String sqft;
  late final String furnished;
  late final String imageAsset;
  late final int monthlyRent;
  late final String securityDeposit;
  late final int serviceFee;
  late final String totalDueTodayApi;
  late final double totalDueToday;

  String listingId = '';
  int? ownerId;
  String ownerName = '';
  String ownerAvatar = '';
  int? enquiryId;

  String get checkInLabel => _formatDate(checkInDate.value);
  String get checkOutLabel => _formatDate(checkOutDate.value);

  bool get isLongStay {
    final s = stayType.toLowerCase().replaceAll(' ', '_').trim();
    return s == 'long_stay' || s.contains('long');
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    print('args====${args['title']}');
    print('args====${args['price']}');
    print('beds====${args['beds']}');
    title = args['title'] as String? ?? 'Modern Room Near 75 Howard Street';
    address = args['address'] as String? ?? '75 Howard St, San Francisco';
    beds = args['beds'] as String? ?? '1 Bed';
    baths = args['baths'] as String? ?? '1 Bath';
    sqft = args['sqft'] as String? ?? '250 Sqft';
    furnished = args['furnished'] as String? ?? 'Furnished';
    moveInDate = args['moveInDate'] as String? ?? '';
    stayType = args['stayType'] as String? ?? 'N?A';
    leaseType = args['leaseType'] as String? ?? 'N?A';
    imageAsset = args['imageAsset'] as String? ?? '';
    monthlyRent = args['monthlyRent'] as int? ?? 120;
    serviceFee = args['serviceFee'] as int? ?? 120;
    listingId = args['listingId'] as String? ?? '0';

    ownerId = args['ownerId'] as int? ?? int.tryParse(args['ownerId']?.toString() ?? '');
    ownerName = args['ownerName'] as String? ?? '';
    ownerAvatar = args['ownerAvatar'] as String? ?? '';
    enquiryId = args['enquiryId'] as int? ?? int.tryParse(args['enquiryId']?.toString() ?? '');

    securityDeposit = args['securityDeposit']?.toString() ?? '0';
    totalDueTodayApi = args['price']?.toString() ?? '0';

    final double price = double.tryParse(totalDueTodayApi) ?? 0;
    final double deposit = double.tryParse(securityDeposit) ?? 0;
    totalDueToday = price + deposit;

    print('listingId: $listingId');
    print('stayType: $stayType (isLongStay: $isLongStay)');
    print('Price: $price');
    print('Security Deposit: $deposit');
    print('Total Due Today: $totalDueToday');
  }

  void selectCheckIn(DateTime date) {
    checkInDate.value = date;
    showCheckInCalendar.value = false;
    if (checkOutDate.value != null && checkOutDate.value!.isBefore(date)) {
      checkOutDate.value = date.add(const Duration(days: 2));
    }
  }

  void selectCheckOut(DateTime date) {
    checkOutDate.value = date;
    showCheckOutCalendar.value = false;
  }

  Future<void> confirmAndPay() async {
    if (!agreedToTerms.value) {
      Get.snackbar('Terms', 'Please agree to Terms of Service', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    // Direct booking and chat redirection for Long Stay
    if (isLongStay) {
      await bookLongStayAndGoToChat();
      return;
    }

    final args = TenantBookingArgs(
      listingId: listingId,
      title: title,
      address: address,
      beds: beds,
      baths: baths,
      sqft: sqft,
      furnished: furnished,
      imageAsset: imageAsset,
      totalAmount: totalDueToday,
      monthlyRent: monthlyRent,
      securityDeposit: 120,
      serviceFee: serviceFee,
      checkInLabel: checkInLabel,
      checkOutLabel: checkOutLabel,
      moveInDate: checkInLabel,
      stayType: stayType,
    );
    Get.to(() => TenantPaymentMethodScreen(), arguments: args.toMap());
  }

  Future<void> bookLongStayAndGoToChat() async {
    isBookingLoading.value = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";
      if (token.isEmpty) {
        Get.snackbar("Error", "Session expired. Please login again.", snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final String url = AppConstant.baseUrl + AppConstant.longStayBooking;
      final Map<String, dynamic> body = {
        "listingId": listingId,
      };

      debugPrint("Calling longStayBooking url: $url with listingId: $listingId");
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      debugPrint("longStayBooking response code: ${response.statusCode}");
      debugPrint("longStayBooking response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          "Success",
          "Booking confirmed successfully!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColor.primaryColor,
          colorText: Colors.white,
        );

        // Fetch detail to get latest enquiryId and owner details if needed
        int ownerIdVal = ownerId ?? 0;
        String ownerNameVal = ownerName.isNotEmpty ? ownerName : 'Landlord';
        String ownerAvatarVal = ownerAvatar;
        int enquiryIdVal = enquiryId ?? 0;
        String propTitle = title;
        String propAddress = address;
        String propImage = imageAsset;

        try {
          final detailUrl = "${AppConstant.baseUrl}${AppConstant.getBookingDetail}$listingId";
          final detailRes = await http.get(
            Uri.parse(detailUrl),
            headers: {
              "Accept": "application/json",
              "Authorization": "Bearer $token",
            },
          );
          if (detailRes.statusCode == 200) {
            final model = GetTenantBookingDetailModel.fromJson(jsonDecode(detailRes.body));
            final d = model.data;
            if (d != null) {
              if (d.owner != null) {
                ownerIdVal = d.owner!.id ?? ownerIdVal;
                ownerNameVal = d.owner!.name ?? ownerNameVal;
                ownerAvatarVal = d.owner!.profilePicUrl ?? ownerAvatarVal;
              }
              if (d.enquiryId != null && d.enquiryId! > 0) {
                enquiryIdVal = d.enquiryId!;
              }
              if (d.title != null && d.title!.isNotEmpty) {
                propTitle = d.title!;
              }
              if (d.address1 != null && d.address1!.isNotEmpty) {
                propAddress = d.address1!;
              }
              if (d.images != null && d.images!.isNotEmpty) {
                propImage = d.images![0].imageUrl ?? propImage;
              }
            }
          }
        } catch (e) {
          debugPrint("Error fetching updated listing detail for chat: $e");
        }

        // Directly navigate to Landlord Chat Screen
        Get.off(
          () => const TenantLandlordChatScreen(),
          arguments: {
            'whichCall': 'enquiry',
            'enquiryId': enquiryIdVal,
            'listingId': listingId,
            'name': ownerNameVal,
            'propertyTitle': propTitle,
            'address': propAddress,
            'imageAsset': propImage,
            'avatar': ownerAvatarVal,
            'checkIn': checkInLabel,
            'checkOut': checkOutLabel,
            'isOnline': false,
            'userId': ownerIdVal,
          },
        );
      } else {
        String msg = "Failed to create booking";
        try {
          final data = jsonDecode(response.body);
          if (data['message'] != null) {
            msg = data['message'].toString();
          }
        } catch (_) {}

        Get.snackbar(
          "Error",
          msg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xffDC2626),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("bookLongStayAndGoToChat error: $e");
      Get.snackbar("Error", "Something went wrong: $e", snackPosition: SnackPosition.BOTTOM);
    } finally {
      isBookingLoading.value = false;
    }
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'Select date';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
