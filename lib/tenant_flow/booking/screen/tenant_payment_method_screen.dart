
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/booking/controller/tenant_payment_method_controller.dart';
import 'package:stay_prime/tenant_flow/booking/widgets/tenant_booking_property_card.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

class TenantPaymentMethodScreen extends StatelessWidget {
  TenantPaymentMethodScreen({super.key});

  final TenantPaymentMethodController controller = Get.put(TenantPaymentMethodController());

  @override
  Widget build(BuildContext context) {
    final c = controller;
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
          'Confirm And Pay',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TenantBookingPropertyCard(booking: c.booking),
                  const SizedBox(height: 8),
                  _totalRow(c),
                  if (c.booking.stayType == 'Short Stay') ...[
                    const SizedBox(height: 20),
                    Text('Payment Details', style: _sectionStyle()),
                    Text('Set Your Payment Preference', style: GoogleFonts.poppins(fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xff4B4F63))),
                    const SizedBox(height: 14),
                    Text('Mobile Money (Campay)', style: _subSectionStyle()),
                    const SizedBox(height: 4),
                    Text(
                      'Pay directly via USSD prompt on your phone',
                      style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xff6B7280)),
                    ),
                    const SizedBox(height: 10),
                    Obx(() => _radioTilePreferPay(
                          c,
                          TenantPaymentOption.mtn,
                          'MTN Mobile Money',
                          ProjectImages.mtn,
                        )),
                    const SizedBox(height: 10),
                    Obx(() => _radioTilePreferPay(
                          c,
                          TenantPaymentOption.orange,
                          'Orange Money',
                          ProjectImages.orangeMoney,
                        )),
                    const SizedBox(height: 12),
                    Obx(() {
                      final isMoMo = c.selectedOption.value == TenantPaymentOption.mtn ||
                          c.selectedOption.value == TenantPaymentOption.orange;
                      if (!isMoMo) return const SizedBox.shrink();

                      final brand = c.selectedOption.value == TenantPaymentOption.mtn ? 'MTN' : 'Orange';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColor.primaryColor.withOpacity(0.4)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.phone_android_rounded, size: 16, color: AppColor.primaryColor),
                                const SizedBox(width: 6),
                                Text(
                                  'Enter $brand Mobile Number',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xff1F2937),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xffF9FAFB),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xffE5E7EB)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: const BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: Color(0xffE5E7EB)),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          '🇨🇲 +237',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xff374151),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: c.phoneController,
                                      keyboardType: TextInputType.phone,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xff111827),
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: '671234567',
                                        hintStyle: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: const Color(0xff9CA3AF),
                                        ),
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'A USSD PIN prompt will appear automatically on your phone to complete payment.',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: const Color(0xff6B7280),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    Text('Card Payment', style: _subSectionStyle()),
                    const SizedBox(height: 8),
                    Obx(() => _radioTileBook(
                          c,
                          TenantPaymentOption.bookNow,
                          'Credit / Debit Card (Stripe)',
                        )),
                  ] else ...[
                    // Payment options commented out for Long Stay as requested
                    // Obx(() => _radioTileBook(
                    //       c,
                    //       TenantPaymentOption.bookNow,
                    //       'Book Now',
                    //     )),
                  ],
                ],
              ),
            ),
          ),
          _footer(c, context),
        ],
      ),
    );
  }

  TextStyle _sectionStyle() => GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600,
      color: const Color(0xff373B51));
  TextStyle _subSectionStyle() => GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600,
      color: const Color(0xff373B51));

  Widget _totalRow(TenantPaymentMethodController c) {
    final isShortStay = c.booking.stayType == 'Short Stay';
    final total = c.booking.totalAmount;
    final totalFormatted = (double.tryParse(total.toString()) ?? 0).toInt();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xffF4F7FF),
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(10),
          bottomLeft: Radius.circular(10),
        ),
      ),
      child: Row(
        children: [
          Text('Total ', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xff143347))),
          Text('(XAF)', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xff6B6E80))),
          const Spacer(),
          Text(
            'XAF $totalFormatted',
            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xff373B51)),
          ),
        ],
      ),
    );
  }

  Widget _paymentLogos() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _logoBadge('VISA', const Color(0xff1A1F71)),
        const SizedBox(width: 4),
        _logoBadge('MC', const Color(0xffEB001B)),
        const SizedBox(width: 4),
        _logoBadge('PP', const Color(0xff003087)),
      ],
    );
  }

  Widget _logoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: GoogleFonts.poppins(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700)),
    );
  }

  Widget _brandChip(String text, Color color) {
    return Container(
      width: 36,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: GoogleFonts.poppins(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
    );
  }

  Widget _radioTileBook(
      TenantPaymentMethodController c,
      TenantPaymentOption option,
      String title,
      ) {
    final selected = c.selectedOption.value == option;

    return InkWell(
      onTap: () => c.selectOption(option),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Custom Radio
            Container(
              height: 25,
              width: 25,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? const Color(0xff2563EB)
                      : Color(0xff111827),
                  width: 1,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? const Color(0xff2563EB)
                      : Colors.transparent,
                ),
              ),
            ),

            const SizedBox(width: 10),

            /// Text + Logos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xff111527),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Image.asset(
                    ProjectImages.paymentMethod,
                    height: 18,
                  ),


                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _radioTilePreferPay(
      TenantPaymentMethodController c,
      TenantPaymentOption option,
      String title,
      String icon,
      ) {
    final selected = c.selectedOption.value == option;

    return InkWell(
      onTap: () => c.selectOption(option),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? AppColor.primaryColor : const Color(0xffE5E7EB),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Custom Radio
            Container(
              height: 22,
              width: 22,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColor.primaryColor
                      : const Color(0xff9CA3AF),
                  width: 1.5,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? AppColor.primaryColor
                      : Colors.transparent,
                ),
              ),
            ),

            const SizedBox(width: 12),

            /// Logo
            Container(
              width: 36,
              height: 26,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: const Color(0xffF9FAFB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xffE5E7EB)),
              ),
              child: Image.asset(
                icon,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(width: 12),

            /// Text
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff111527),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _savedCardTile(
    TenantPaymentMethodController c,
    TenantPaymentOption option,
    String title,
    String expiry,
      String icon,
      {
    bool isDefault = false,
  }) {
    final selected = c.selectedOption.value == option;
    return InkWell(
      onTap: () => c.selectOption(option),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColor.primaryColor : AppColor.whiteColor),
        ),
        child: Row(
          children: [

            Radio<TenantPaymentOption>(
              value: option,
              groupValue: c.selectedOption.value,
              onChanged: (_) => c.selectOption(option),
              activeColor: AppColor.primaryColor,
            ),
            Image.asset(icon,width: 30,height: 20,),
            // Icon(Icons.credit_card, color: AppColor.primaryColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Text(expiry, style: GoogleFonts.poppins(fontSize: 10,
                      color: AppColor.textColor,fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            if (isDefault) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xffEDF6FC),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('Default', style: GoogleFonts.poppins(fontSize: 9, color: AppColor.primaryColor, fontWeight: FontWeight.w600)),
              ),
            ],
            if (!isDefault) Icon(Icons.more_vert, size: 22, color: AppColor.blackColor),
          ],
        ),
      ),
    );
  }

  Widget _addCardButton(TenantPaymentMethodController c) {
    return InkWell(
      onTap: c.openAddCard,
      borderRadius: BorderRadius.circular(9),
      child: DottedBorder(padding: EdgeInsets.symmetric(horizontal: 10,vertical: 15),
        color: AppColor.primaryColor,
        strokeWidth: 1.5,
        dashPattern: const [6, 4],
        borderType: BorderType.RRect,
        radius: const Radius.circular(9),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(ProjectImages.addNewCard,width: 15,height: 15,),
            const SizedBox(width: 8),
            Text('Add a New Card', style: GoogleFonts.inter(color: AppColor.primaryColor,
                fontWeight: FontWeight.w500, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _footer(TenantPaymentMethodController c, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        children: [
          Material(
            color: AppColor.primaryColor,
            borderRadius: BorderRadius.circular(5),
            child: InkWell(
              onTap: () {
                c.handlePayment(context);
              },
              borderRadius: BorderRadius.circular(5),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    c.booking.stayType == 'Long Stay' ? "Confirm Booking & Chat" : 'Continue to pay',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(color: AppColor.whiteColor, fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(c.booking.stayType == 'Long Stay' ? Icons.chat_bubble_outline : Icons.lock_outline, size: 14, color: AppColor.textColor),
              const SizedBox(width: 6),
              Text(
                c.booking.stayType == 'Long Stay' ? 'Direct Booking • Instant Chat with Landlord' : 'Encrypted & 100% Secure Payments',
                style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500, color: AppColor.textColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
