import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/booking/controller/tenant_add_card_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

class TenantAddCardScreen extends StatelessWidget {
  TenantAddCardScreen({super.key});

  final TenantAddCardController controller = Get.put(TenantAddCardController());

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text('Add Card', style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add Card Details', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600,
                  color: AppColor.textColor)),
                  const SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 15,vertical: 15),
                    decoration: BoxDecoration(
                        color: AppColor.whiteColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: AppColor.blackColor.withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(5, 3)
                          )
                        ]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Card Number'),
                        _field(c.cardNumberController, '0000 0000 0000 0000', keyboardType: TextInputType.number),
                        const SizedBox(height: 16),
                        _label('Card Holder Name'),
                        _field(c.cardHolderController, 'Full Name'),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Expiration Date'),
                                  _field(c.expiryController, 'MM / DD / YY',
                                      suffix: Padding(
                                        padding: const EdgeInsets.all(18.0),
                                        child: SvgPicture.asset(ProjectImages.monthlyRent,color: Color(0xff9C9FAF),width: 15,height: 15,),
                                      )),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('CVV'),
                                  _field(c.cvvController, '0000', keyboardType: TextInputType.number, obscure: true),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Obx(
                              () => Row(
                            children: [
                              Checkbox(
                                value: c.saveCard.value,
                                onChanged: (v) => c.saveCard.value = v ?? false,
                                activeColor: AppColor.primaryColor,
                              ),
                              Expanded(
                                child: Text(
                                  'Save this card for the future purpose',
                                  style: GoogleFonts.inter(fontSize: 12,color: Color(0xff4B4F63),fontWeight: FontWeight.w400),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              children: [
                Material(
                  color: AppColor.primaryColor,
                  borderRadius: BorderRadius.circular(4),
                  child: InkWell(
                    onTap: c.continueToPay,
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'Continue to pay',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock, size: 14, color: AppColor.textColor),
                    const SizedBox(width: 6),
                    Text('Encrypted & 100% Secure Payments', style: GoogleFonts.poppins(fontSize: 10,
                        color:  AppColor.textColor)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500,color: Color(0xff373B51))),
      );

  Widget _field(TextEditingController ctrl, String hint, {Widget? suffix, TextInputType? keyboardType, bool obscure = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: GoogleFonts.poppins(color: const Color(0xff373B51), fontSize: 13,fontWeight: FontWeight.w400),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: const Color(0xff373B51), fontSize: 13,fontWeight: FontWeight.w400),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xff9C9FAF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
        ),
      ),
    );
  }
}
