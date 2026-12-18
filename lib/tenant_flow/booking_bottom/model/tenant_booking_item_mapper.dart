import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';

extension TenantBookingItemMapper on TenantBookingItem {
  TenantBookingArgs toBookingArgs() {
    return TenantBookingArgs(
      listingId:  listingId,
      title: title,
      address: address,
      beds: '1 Bed',
      baths: '1 Bath',
      sqft: '250 Sqft',
      furnished: 'Furnished',
      imageAsset: imageAsset,
      totalAmount: 360,
      monthlyRent: 120,
      securityDeposit: 120,
      serviceFee: 120,
      moveInDate: moveInDate,
      minimumStay: duration,
      checkInLabel: moveInDate,
      checkOutLabel: '01 May 2026',
      bookingId: 'HL-2026-05-26-00$id',
    );
  }
}
