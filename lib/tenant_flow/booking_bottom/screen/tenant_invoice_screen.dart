import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/tenant_invoice_controller.dart';
import 'package:stay_prime/utils/app_color.dart';

class TenantInvoiceScreen extends StatelessWidget {
  TenantInvoiceScreen({super.key});

  final TenantInvoiceController controller = Get.put(TenantInvoiceController());

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final b = c.booking;
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text(
          'Invoice',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Obx((){
              return
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kvColumn('Booking ID', c.bookingId.toString() ?? '—'),
                    _kvColumn('Date Issued', c.dateIssued.toString()),
                    const _SectionDivider(),
                    _sectionLabel('Guest Detail'),
                    _kvRow('Name', c.guestName),
                    _kvRow('Phone', c.guestPhone),
                    _kvRow('Email', c.guestEmail),
                    const _SectionDivider(),
                    _sectionLabel('Property Details'),
                    _kvRow('Hotel Name', b.title),
                    _kvRow('Location', b.address),
                    _kvRow('Stay Dates', '${b.checkInLabel} to ${b.checkOutLabel}'),
                    _kvRow('Room Type', c.roomType),
                    // _kvRow('Guests', c.guestCount),
                    const _SectionDivider(),
                    _sectionLabel('Payment Summary'),
                    _kvRow('Room Charges', 'XAF ${c.roomCharges}'),
                    // _kvRow('Tax & Fees', '\$${c.taxAndFees}'),
                    _kvRow('Total Paid', 'XAF ${c.totalPaid}', bold: true),
                    _kvRow('Payment Method', c.paymentMethod),
                    _kvRow('Transaction ID', c.transactionId),
                    const _SectionDivider(),
                    _sectionLabel('Refund & Cancellation Policy'),
                    const SizedBox(height: 8),
                    ...c.refundPolicy.map(
                          (line) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColor.textColor,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
            }),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColor.textColor,
        ),
      ),
    );
  }

  Widget _kvRow(String key, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row  (
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$key : ",
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColor.textColor,
            ),
          ),
          SizedBox(width: 10,),
          key=='Transaction ID'?
          Expanded(
            // flex: 1,
            child: Text(
              value,
              maxLines: 2,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight:/* bold ? FontWeight.w700 :*/ FontWeight.w500,
                color: AppColor.textColor,
              ),
            ),
          ):
          Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight:/* bold ? FontWeight.w700 :*/ FontWeight.w500,
              color: AppColor.textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kvColumn(String key, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            key,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColor.textColor,
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight:FontWeight.w500,
              color: AppColor.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(color: Color(0xffE5E7EB), height: 1),
    );
  }
}
