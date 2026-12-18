import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/booking/screen/tenant_booking_confirmed_screen.dart';

class TenantAddCardController extends GetxController {
  final cardNumberController = TextEditingController();
  final cardHolderController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();

  final RxBool saveCard = true.obs;
  late TenantBookingArgs booking;

  @override
  void onInit() {
    super.onInit();
    booking = TenantBookingArgs.fromMap(Get.arguments as Map<String, dynamic>? ?? {});
  }

  void continueToPay() {
    if (cardNumberController.text.trim().length < 12) {
      Get.snackbar('Card', 'Enter a valid card number', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final id = booking.bookingId ??
        'HL-${DateTime.now().toIso8601String().substring(0, 10).replaceAll('-', '')}-00123';
    final confirmed = TenantBookingArgs(
      listingId: '',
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
    );
    Get.off(
      () => TenantBookingConfirmedScreen(),
      arguments: confirmed.toMap(),
    );
  }

  @override
  void onClose() {
    cardNumberController.dispose();
    cardHolderController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.onClose();
  }
}
