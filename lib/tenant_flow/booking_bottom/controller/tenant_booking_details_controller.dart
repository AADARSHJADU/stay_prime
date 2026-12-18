import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/profile/help_support/screen/help_support_screen.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/app_constant.dart';
import '../../booking/model/get_tenant_booking_detail_model.dart';
import '../../inquiry_chat/screen/inquiry_chat_screen.dart';

class BookingStatusStep {
  BookingStatusStep({
    required this.title,
    required this.date,
    required this.completed,
  });

  final String title;
  final String date;
  final bool completed;
}

class TenantBookingDetailsController extends GetxController {
  late final TenantBookingArgs booking;
  RxString listingId="".obs;
  RxString bookingId="".obs;

  final List<BookingStatusStep> statusSteps = [
    BookingStatusStep(
      title: 'Booking Confirmed',
      date: 'April 24, 2026',
      completed: true,
    ),
    BookingStatusStep(
      title: 'Payment Completed',
      date: 'April 24, 2026',
      completed: true,
    ),
    BookingStatusStep(
      title: 'Landlord Contacted',
      date: 'April 24, 2026',
      completed: true,
    ),
    BookingStatusStep(
      title: 'Move-in Upcoming',
      date: 'April 24, 2026',
      completed: false,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    listingId.value= args['listingId'];
    if (args is TenantBookingArgs) {
      booking = args;
    } else if (args is Map<String, dynamic>) {
      booking = TenantBookingArgs.fromMap(args);
    } else {
      booking = TenantBookingArgs.fromMap({});
    }

    fetchListingDetail(listingId.toString());
  }

  void onHelp() {
    // Get.snackbar(
    //   'Help',
    //   'Support will contact you shortly.',
    //   snackPosition: SnackPosition.BOTTOM,
    // );
    Get.to(HelpSupportScreen());
  }

  void viewDocument(String name) {
    Get.snackbar(
      'Document',
      'Opening $name...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void messageLandlord() {

    Get.to(
          () => InquiryChatScreen(),
      arguments: {
        'listingId': listingId.value,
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
    );
    // TenantAccessGuard.openLandlordChat({
    //   'name': booking.landlordName,
    //   'propertyTitle': booking.title,
    //   'address': booking.address,
    //   'imageAsset': booking.imageAsset,
    //   'checkIn': booking.moveInDate,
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
  void callLandlord() {
    TenantAccessGuard.openLandlordCall(
      context: {'name': booking.landlordName},
    );
  }

  void cancelBooking() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColor.whiteColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          'Cancel Booking',
          style: GoogleFonts.poppins(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel this booking? Cancellation policies may apply.',
          style: GoogleFonts.poppins(
            color: AppColor.blackColor,
            fontWeight: FontWeight.w400,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(
              'No',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              showCancelBookingDialog();
            },
            child: Text(
              'Yes, Cancel',
              style: GoogleFonts.poppins(
                color: Color(0xffFF2525),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showCancelBookingDialog() {

    final TextEditingController reasonController =
    TextEditingController();

    Get.dialog(
      AlertDialog(backgroundColor: AppColor.whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        title:  Text('Cancel Booking', style: GoogleFonts.poppins(
          color: AppColor.blackColor,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

             Text(
              'Are you sure you want to cancel booking?',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: reasonController,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w400
              ),
              cursorColor: AppColor.primaryColor,
              keyboardType: TextInputType.name,
              decoration: InputDecoration(
                hintText: 'Enter cancellation reason',
                hintStyle: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w400
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color:AppColor.blackColor,width: 1)
                ),
                focusedBorder:  OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color:AppColor.primaryColor,width: 1)
                ),
                focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color:AppColor.blackColor,width: 1)
                ),
                errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color:AppColor.blackColor,width: 1)
                ),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color:AppColor.blackColor,width: 1)
                ),
                disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color:AppColor.blackColor,width: 1)
                ),
              ),
            ),
          ],
        ),

        actions: [

          TextButton(
            onPressed: () {
              Get.back();
            },
            child:  Text('No',  style: GoogleFonts.poppins(
              color: AppColor.blackColor,
              fontWeight: FontWeight.w400,
              fontSize: 14,
            ),),
          ),
          TextButton(
            onPressed: () {

              if (reasonController.text.trim().isEmpty) {

                Get.snackbar(
                  'Required',
                  'Please enter cancellation reason',
                  snackPosition: SnackPosition.BOTTOM,
                );

                return;
              }

              Get.back();

              Get.back();

              Get.snackbar(
                'Cancelled',
                'Your booking has been cancelled.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: Text(
              'Yes',
              style: GoogleFonts.poppins(
                color: Color(0xffFF2525),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  final RxBool isLoading = false.obs;
  final Rxn<GetTenantBookingDetailDataModel> listingDetail = Rxn<GetTenantBookingDetailDataModel>();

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
