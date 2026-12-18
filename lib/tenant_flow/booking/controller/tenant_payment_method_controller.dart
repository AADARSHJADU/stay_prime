import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/booking/screen/tenant_add_card_screen.dart';
import 'package:stay_prime/tenant_flow/booking/screen/tenant_booking_confirmed_screen.dart';
import 'package:stay_prime/tenant_flow/chat/screen/tenant_landlord_chat_screen.dart';

import '../../../common/notification_service.dart';
import '../../../socket_service/stripe_service.dart';
import '../../../utils/app_color.dart';
import '../../../utils/app_constant.dart';
import '../model/get_tenant_booking_detail_model.dart';
import '../model/payments_initiate_model.dart';

enum TenantPaymentOption { bookNow, mtn, orange, visa4242, master5555 }

class TenantPaymentMethodController extends GetxController {
  final Rx<TenantPaymentOption> selectedOption = TenantPaymentOption.bookNow.obs;
  late TenantBookingArgs booking;
  final TextEditingController phoneController = TextEditingController();

  PaymentsInitiateModel? paymentsInitiateModel;
  Timer? _paymentStatusTimer;
  int _secondsElapsed = 0;
  static const int maxTimeoutSeconds = 90;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is TenantBookingArgs) {
      booking = args;
      print('booking===${booking.listingId}');
      print('stayType===${booking.stayType}');
    } else if (args is Map<String, dynamic>) {
      booking = TenantBookingArgs.fromMap(args);
    } else {
      booking = TenantBookingArgs.fromMap({});
    }

    // Default to MTN Mobile Money for Short Stay bookings
    if (booking.stayType == 'Short Stay') {
      selectedOption.value = TenantPaymentOption.mtn;
    }
  }

  void selectOption(TenantPaymentOption option) => selectedOption.value = option;

  void openAddCard() {
    Get.to(() => TenantAddCardScreen(), arguments: booking.toMap());
  }

  // void continueToPay(String listingId,String amount,String paymentGateway,) async {
  //
  //   // paymentsInitiate();
  //   try {
  //     // final amount = 10.0;
  //     final currency = "USD";
  //     final amountInCents = (double.parse(amount) * 100).toInt().toString();
  //
  //     // Step 1: Create Payment Intent on backend/Stripe
  //     final paymentIntentData = await StripeService.createPaymentIntent(
  //       amount: amountInCents,
  //       currency: currency,
  //       // wooOrderId: yourWooOrderId, // agar order id hai to pass karo
  //     );
  //
  //     final clientSecret = paymentIntentData['client_secret'];
  //     if (clientSecret == null || clientSecret.isEmpty) {
  //       debugPrint('Error: client_secret not received');
  //       return;
  //     }
  //     debugPrint('client_secret received:$clientSecret');
  //     // Step 2: Open Payment Sheet with correct client secret
  //     final result = await StripeService.processPayment(
  //       clientSecret: clientSecret,
  //       amount: double.parse(amount),
  //       currency: currency,
  //     );
  //     debugPrint('result:$result');
  //     if (result != null && result['success'] == true) {
  //       debugPrint('Payment success paymentIntentId : ${result['paymentIntentId']}');
  //
  //       paymentsInitiate(listingId,amount);
  //     } else {
  //       debugPrint('Payment failed or cancelled');
  //     }
  //   } catch (e) {
  //     debugPrint('continueToPay error: $e');
  //   }
  // }

  void handlePayment(BuildContext context) {
    if (booking.stayType == 'Long Stay') {
      longStayBooking(booking.listingId);
      return;
    }

    if (selectedOption.value == TenantPaymentOption.mtn ||
        selectedOption.value == TenantPaymentOption.orange) {
      final phone = phoneController.text.trim();
      String cleanNumber = phone.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleanNumber.length == 9) {
        cleanNumber = '237$cleanNumber';
      }

      if (cleanNumber.length < 9) {
        Get.snackbar(
          'Phone Number Required',
          'Please enter a valid Mobile Money number (e.g. 671234567)',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xffDC2626),
          colorText: Colors.white,
        );
        return;
      }

      final gateway = selectedOption.value == TenantPaymentOption.mtn ? 'mtn' : 'orange';
      processMobileMoneyPayment(
        context: context,
        listingId: booking.listingId,
        amount: booking.totalAmount,
        gateway: gateway,
        mobileNumber: cleanNumber,
      );
    } else {
      // Default / Stripe payment
      continueToPay(booking.listingId, booking.totalAmount.toString(), 'stripe');
    }
  }

  Future<void> processMobileMoneyPayment({
    required BuildContext context,
    required String listingId,
    required double amount,
    required String gateway,
    required String mobileNumber,
  }) async {
    try {
      _showInitiatingDialog(context);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";
      if (token.isEmpty) {
        if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
        Get.snackbar("Error", "Session expired. Please login again.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xffDC2626),
            colorText: Colors.white);
        return;
      }

      final String url = AppConstant.baseUrl + AppConstant.paymentsInitiate;
      final Map<String, dynamic> body = {
        "listingId": listingId,
        "amount": amount.toInt() == amount ? amount.toInt() : amount,
        "paymentGateway": gateway.toLowerCase(),
        "payerMobileNumber": mobileNumber,
        "currency": "XAF",
      };

      debugPrint("Initiating Campay Payment: $url | Body: ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      // Close initiating loader
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();

      debugPrint("Initiate Status Code: ${response.statusCode}");
      debugPrint("Initiate Response: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data['status'] == 'success' || data['data'] != null) {
          final paymentId = data['data']?['paymentId']?.toString() ?? '';
          if (paymentId.isEmpty) {
            Get.snackbar("Error", "Payment ID not received from server.",
                snackPosition: SnackPosition.BOTTOM);
            return;
          }

          // Show USSD Waiting for PIN dialog
          if (!context.mounted) return;
          _showWaitingForPinDialog(
            context: context,
            paymentId: paymentId,
            gateway: gateway,
            amount: amount,
            mobileNumber: mobileNumber,
            onCancel: () {
              cancelPolling();
              Get.snackbar("Payment Cancelled", "Payment authorization was cancelled.",
                  snackPosition: SnackPosition.BOTTOM);
            },
          );

          // Start polling every 3 seconds
          _startMobileMoneyPolling(
            context: context,
            paymentId: paymentId,
            token: token,
          );
        } else {
          Get.snackbar("Error", data['message'] ?? "Failed to initiate payment",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xffDC2626),
              colorText: Colors.white);
        }
      } else {
        Get.snackbar(
          "Error",
          data['message'] ?? "Payment initiation failed (${response.statusCode})",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xffDC2626),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (context.mounted) {
        try {
          Navigator.of(context, rootNavigator: true).pop();
        } catch (_) {}
      }
      debugPrint("processMobileMoneyPayment Error: $e");
      Get.snackbar("Error", e.toString().replaceAll("Exception: ", ""),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xffDC2626),
          colorText: Colors.white);
    }
  }

  void _startMobileMoneyPolling({
    required BuildContext context,
    required String paymentId,
    required String token,
  }) {
    _secondsElapsed = 0;
    cancelPolling();

    _paymentStatusTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      _secondsElapsed += 3;

      if (_secondsElapsed >= maxTimeoutSeconds) {
        cancelPolling();
        if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
        Get.snackbar(
          "Payment Timed Out",
          "Payment timed out. Please check if you entered your PIN and try again.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xffD97706),
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
        return;
      }

      try {
        final statusUrl = "${AppConstant.baseUrl}${AppConstant.checkPaymentStatus}$paymentId";
        final response = await http.get(
          Uri.parse(statusUrl),
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        );

        debugPrint("Polling Campay status ($paymentId) [${_secondsElapsed}s]: ${response.statusCode} - ${response.body}");

        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          final status = (json["data"]?["status"] ?? "").toString().toLowerCase();
          final bookingId = json["data"]?["bookingId"]?.toString();

          if (status == "successful") {
            cancelPolling();
            if (context.mounted) Navigator.of(context, rootNavigator: true).pop();

            final confirmed = TenantBookingArgs(
              title: booking.title,
              address: booking.address,
              beds: booking.beds,
              baths: booking.baths,
              sqft: booking.sqft,
              furnished: booking.furnished,
              imageAsset: booking.imageAsset,
              totalAmount: booking.totalAmount,
              monthlyRent: booking.monthlyRent,
              securityDeposit: booking.securityDeposit,
              serviceFee: booking.serviceFee,
              checkInLabel: booking.checkInLabel,
              checkOutLabel: booking.checkOutLabel,
              moveInDate: booking.moveInDate,
              minimumStay: booking.minimumStay,
              leaseType: booking.leaseType,
              landlordName: booking.landlordName,
              bookingId: bookingId ?? 'BK-${DateTime.now().millisecondsSinceEpoch}',
              listingId: booking.listingId,
              stayType: booking.stayType,
            );

            Get.off(
              () => TenantBookingConfirmedScreen(),
              arguments: confirmed.toMap(),
            );
          } else if (status == "failed") {
            cancelPolling();
            if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
            Get.snackbar(
              "Payment Declined",
              "Payment was declined or failed on your Mobile Money account.",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xffDC2626),
              colorText: Colors.white,
            );
          }
        }
      } catch (e) {
        debugPrint("Polling network error (retrying): $e");
      }
    });
  }

  void cancelPolling() {
    _paymentStatusTimer?.cancel();
    _paymentStatusTimer = null;
    _secondsElapsed = 0;
  }

  void _showInitiatingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColor.primaryColor),
                const SizedBox(height: 16),
                Text(
                  "Initiating Payment...",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Connecting to Campay gateway",
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showWaitingForPinDialog({
    required BuildContext context,
    required String paymentId,
    required String gateway,
    required double amount,
    required String mobileNumber,
    required VoidCallback onCancel,
  }) {
    final isMtn = gateway.toLowerCase() == 'mtn';
    final brandColor = isMtn ? const Color(0xffFFCC00) : const Color(0xffFF6600);
    final brandName = isMtn ? 'MTN Mobile Money' : 'Orange Money';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            actionsPadding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: brandColor.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.phonelink_ring_rounded,
                    color: isMtn ? const Color(0xffB45309) : const Color(0xffC2410C),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Authorize on Phone",
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xff111827)),
                      ),
                      Text(
                        brandName,
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: isMtn ? const Color(0xffB45309) : const Color(0xffC2410C)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "A payment prompt of XAF ${(amount).toInt()} has been sent to your phone ($mobileNumber).",
                  style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xff4B5563)),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xffF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xffE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: isMtn ? const Color(0xffB45309) : const Color(0xffC2410C),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Please enter your Mobile Money PIN on your phone screen...",
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xff1F2937)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx, rootNavigator: true).pop();
                  onCancel();
                },
                child: Text(
                  "Cancel Payment",
                  style: GoogleFonts.poppins(color: const Color(0xffDC2626), fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void continueToPay(
      String listingId,
      String amount,
      String paymentGateway,
      ) async {
    try {

      final currency = "USD";

      await paymentsInitiate(listingId, amount);

      final clientSecret = paymentsInitiateModel?.data?.clientSecret;
      final paymentId = paymentsInitiateModel?.data?.paymentId;

      if (clientSecret == null || clientSecret.isEmpty) {
        debugPrint("Client Secret not found");
        return;
      }

      final result = await StripeService.processPayment(
        clientSecret: clientSecret,
        amount: double.parse(amount),
        currency: currency,
      );

      if (result != null && result['success'] == true) {
        debugPrint("Payment Success");
        debugPrint("PaymentId: $paymentId");

        if (paymentId != null && paymentId.isNotEmpty) {
          startPaymentStatusPolling(paymentId);
        }

      } else {
        debugPrint("Payment Failed");
      }
    } catch (e) {
      debugPrint("continueToPay Error: $e");
    }
  }

  Future<void> paymentsInitiate(String listingId, String amount) async {
    debugPrint('paymentsInitiateApi');

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";
      if (token.isEmpty) {
        debugPrint("Token not found");
        return;
      }

      final String url = AppConstant.baseUrl + AppConstant.paymentsInitiate;


      debugPrint('paymentsInitiateApi===$url');
      debugPrint('token===$token');


      final Map<String, dynamic> body = {
        "listingId": listingId,
        "amount": amount,
        "paymentGateway": "stripe",
        "currency": "USD",
      };

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        paymentsInitiateModel =
            PaymentsInitiateModel.fromJson(jsonDecode(response.body));

        debugPrint("PaymentId : ${paymentsInitiateModel?.data?.paymentId}");
        debugPrint("ClientSecret : ${paymentsInitiateModel?.data?.clientSecret}");
      } else {
        debugPrint("Status Code : ${response.statusCode}");
        debugPrint(response.body);

        final data = jsonDecode(response.body);
        debugPrint("paymentsInitiate Error: ${data['message']}");
        Get.snackbar(
          "Error",
          data['message'] ?? "Something went wrong",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("paymentsInitiate Error: $e");
    }
  }


  Future<void> checkPaymentStatus(String paymentId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";

      final response = await http.get(
        Uri.parse(
          "${AppConstant.baseUrl}${AppConstant.checkPaymentStatus}$paymentId",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        final status = json["data"]["status"];
        final bookingId = json["data"]["bookingId"];

        debugPrint("Payment bookingId : $bookingId");
        debugPrint("Payment Status : $status");

        if (status == "successful") {
          debugPrint("Payment Verified Successfully");

          // Stop polling
          _paymentStatusTimer?.cancel();
          _paymentStatusTimer = null;
          // final id = 'HL-${DateTime.now().toIso8601String().substring(0, 10).replaceAll('-', '')}-00123';
            final confirmed = TenantBookingArgs(
              title: booking.title,
              address: booking.address,
              beds: booking.beds,
              baths: booking.baths,
              sqft: booking.sqft,
              furnished: booking.furnished,
              imageAsset: booking.imageAsset,
              totalAmount: booking.totalAmount,
              monthlyRent: booking.monthlyRent,
              securityDeposit: booking.securityDeposit,
              serviceFee: booking.serviceFee,
              checkInLabel: booking.checkInLabel,
              checkOutLabel: booking.checkOutLabel,
              moveInDate: booking.moveInDate,
              minimumStay: booking.minimumStay,
              leaseType: booking.leaseType,
              landlordName: booking.landlordName,
              bookingId: bookingId,
              listingId: booking.listingId,
              stayType: booking.stayType,

            );
            Get.off(
              () => TenantBookingConfirmedScreen(),
              arguments: confirmed.toMap(),
            );

          // Success ke baad jo karna ho
          // Get.offAll(() => SuccessScreen());
        }
      } else {
        debugPrint("Status API Error : ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("checkPaymentStatus Error : $e");
    }
  }


  void startPaymentStatusPolling(String paymentId) {
    // Agar pehle se timer chal raha ho
    _paymentStatusTimer?.cancel();

    _paymentStatusTimer = Timer.periodic(
      const Duration(seconds: 3),
          (timer) async {
        await checkPaymentStatus(paymentId);
      },
    );
  }


  Future<void> longStayBooking(String listingId) async {
    debugPrint('longStayBooking===$listingId');

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";
      if (token.isEmpty) {
        debugPrint("Token not found");
        return;
      }

      final String url = AppConstant.baseUrl + AppConstant.longStayBooking;

      final Map<String, dynamic> body = {
        "listingId": listingId,
      };
      debugPrint("url===$url");
      debugPrint("token===$token");

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );
      debugPrint("Status Code : ${response.statusCode}");
      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("successfully payment on the site");
        Get.snackbar(
          "Success",
          "Booking confirmed successfully!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColor.primaryColor,
          colorText: Colors.white,
        );
        await _navigateToLandlordChat(listingId);
      } else {
        debugPrint("Status Code : ${response.statusCode}");
        debugPrint(response.body);

        final data = jsonDecode(response.body);

        Get.snackbar(
          "Error",
          data['message'] ?? "Something went wrong",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("longStayBooking Error: $e");
    }
  }

  Future<void> _navigateToLandlordChat(String listingId) async {
    int ownerIdVal = 0;
    String ownerNameVal = booking.landlordName;
    String ownerAvatarVal = '';
    int enquiryIdVal = 0;
    String propTitle = booking.title;
    String propAddress = booking.address;
    String propImage = booking.imageAsset;

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";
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
            ownerIdVal = d.owner!.id ?? 0;
            ownerNameVal = d.owner!.name ?? ownerNameVal;
            ownerAvatarVal = d.owner!.profilePicUrl ?? '';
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
      debugPrint("Error fetching detail for chat: $e");
    }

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
        'checkIn': booking.checkInLabel,
        'checkOut': booking.checkOutLabel,
        'isOnline': false,
        'userId': ownerIdVal,
      },
    );
  }

  @override
  void onClose() {
    cancelPolling();
    phoneController.dispose();
    super.onClose();
  }

  // Future<void> paymentsInitiate(String listingId,String amount) async {
  //   debugPrint('paymentsInitiate');
  //   try {
  //
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //
  //     String token = prefs.getString("token") ?? "";
  //     if (token == null || token.isEmpty) {
  //       debugPrint("Token not found");
  //       return;
  //     }
  //
  //     final String url =AppConstant.baseUrl + AppConstant.paymentsInitiate;
  //
  //     final Map<String, dynamic> body = {
  //       "listingId": listingId,
  //       "amount":amount,
  //       "paymentGateway": 'stripe',
  //       // "payerMobileNumber": number,
  //       "currency": "USD"
  //     };
  //
  //     debugPrint("url => $url");
  //     debugPrint("paymentsInitiate Body => ${jsonEncode(body)}");
  //
  //     final response = await http.post(
  //       Uri.parse(url),
  //       headers: {
  //         "Content-Type": "application/json",
  //         "Authorization": "Bearer $token",
  //       },
  //       body: jsonEncode(body),
  //     );
  //
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       debugPrint("paymentsInitiate successfully");
  //       debugPrint(response.body);
  //     } else {
  //       debugPrint("paymentsInitiate Failed to ");
  //       debugPrint("paymentsInitiateStatus Code: ${response.statusCode}");
  //       debugPrint(response.body);
  //     }
  //   } catch (e) {
  //     debugPrint("paymentsInitiate Error: $e");
  //   }
  // }



  void continueToPayNew() {
    final id = 'HL-${DateTime.now().toIso8601String().substring(0, 10).replaceAll('-', '')}-00123';
    final confirmed = TenantBookingArgs(
      title: booking.title,
      address: booking.address,
      beds: booking.beds,
      baths: booking.baths,
      sqft: booking.sqft,
      furnished: booking.furnished,
      imageAsset: booking.imageAsset,
      totalAmount: booking.totalAmount,
      monthlyRent: booking.monthlyRent,
      securityDeposit: booking.securityDeposit,
      serviceFee: booking.serviceFee,
      checkInLabel: booking.checkInLabel,
      checkOutLabel: booking.checkOutLabel,
      moveInDate: booking.moveInDate,
      minimumStay: booking.minimumStay,
      leaseType: booking.leaseType,
      landlordName: booking.landlordName,
      bookingId: id,
      listingId: booking.listingId,
    );
    Get.off(
      () => TenantBookingConfirmedScreen(),
      arguments: confirmed.toMap(),
    );
  }
// }
}
