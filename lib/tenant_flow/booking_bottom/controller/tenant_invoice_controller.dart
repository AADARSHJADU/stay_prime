import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';

import '../../../utils/app_constant.dart';
import '../model/get_tenant_booking_invoice_model.dart';

class TenantInvoiceController extends GetxController {
  late final TenantBookingArgs booking;

  // final String guestName = 'Jack Ryan';
  // final String guestPhone = '+1 (415) 555-0123';
  // final String guestEmail = 'jack.ryan@email.com';
  // final String roomType = 'Modern Room';
  // final String guestCount = '1 Guest';
  // final String paymentMethod = 'Card';
  // final String transactionId = 'TXN-20260424-88341';
  // RxString dateIssued = ''.obs;
   RxString paymentId = ''.obs;
   RxString bookingId = ''.obs;

  final Rx<GetTenantBookingInvoiceDataModel?> invoice = Rx<GetTenantBookingInvoiceDataModel?>(null);
  final List<String> refundPolicy = const [
    'Full refund if cancelled 7+ days before move-in.',
    '50% refund if cancelled 3–6 days before move-in.',
    'No refund if cancelled within 2 days of move-in.',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    paymentId.value = args['paymentId'];
    bookingId.value = args['bookingId'];
    if (args is TenantBookingArgs) {
      booking = args;
    } else if (args is Map<String, dynamic>) {
      booking = TenantBookingArgs.fromMap(args);
    } else {
      booking = TenantBookingArgs.fromMap({});
    }

    tenantInvoice(paymentId.value);

  }
  final RxBool isLoading = false.obs;
  // int get roomCharges => 300;
  // int get taxAndFees => 60;
  // double get totalPaid => booking.totalAmount;




  // ---- Convenience getters used by the UI ----
  String get dateIssued => invoice.value?.dateIssued ?? '—';

  String get guestName => invoice.value?.guestDetail?.name ?? '—';
  String get guestPhone => invoice.value?.guestDetail?.phone ?? '—';
  String get guestEmail => invoice.value?.guestDetail?.email ?? '—';

  String get hotelName => invoice.value?.propertyDetails?.hotelName ?? '—';
  String get location => invoice.value?.propertyDetails?.location ?? '—';
  String get stayDate => invoice.value?.propertyDetails?.stayDate ?? '—';
  String get roomType => invoice.value?.propertyDetails?.roomType ?? '—';

  num get roomCharges => invoice.value?.paymentSummary?.roomCharges ?? 0;
  num get securityDeposit => invoice.value?.paymentSummary?.securityDeposit ?? 0;
  num get totalPaid => invoice.value?.paymentSummary?.totalPaid ?? 0;
  String get paymentMethod => invoice.value?.paymentSummary?.paymentMethod ?? '—';
  String get transactionId => invoice.value?.paymentSummary?.transactionId ?? '—';

  Future<void> tenantInvoice(String value) async {
    debugPrint('tenantInvoice');



    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');



      final String url = '${AppConstant.baseUrl}${AppConstant.tenantInvoice}$value';
      debugPrint('tenantInvoice URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('tenantInvoice status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final model = GetTenantBookingInvoiceModel.fromJson(decoded);
        invoice.value = model.data;
        debugPrint('success: fetched invoice for booking ${invoice.value?.bookingId}');
        debugPrint('success: fetched invoice for booking ${invoice.value?.guestDetail!.name}');

      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error getTenantBookings: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
