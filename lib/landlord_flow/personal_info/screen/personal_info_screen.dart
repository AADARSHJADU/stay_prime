import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

import '../controller/personal_info_controller.dart';

class PersonalInfoScreen extends StatelessWidget {
  PersonalInfoScreen({super.key});

  final PersonalInfoController controller = Get.put(PersonalInfoController());

  static const Color _lightBlueCircle = Color(0xffF0F6FD);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, color: AppColor.textColor, size: 28),
          onPressed: controller.onBack,
        ),
        centerTitle: true,
        title: Text(
          'Landlords Onboarding',
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Obx(
              () => _LandlordStepper(
                currentIndex: controller.currentStepIndex.value,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(() {
                final step = controller.currentStepIndex.value;
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: step == 0
                      ? _buildPersonalInfoStep(controller)
                      : step == 1
                      ? _buildBusinessInfoStep(controller)
                      : _buildVerificationStep(controller),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Obx(() => _buildBottomActions(controller)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoStep(PersonalInfoController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Tell us about you',
            style: TextStyle(
              color: AppColor.textColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'This information helps tenants learn more about you.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColor.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 28),
        Center(child: _profilePhotoBlock(c)),
        const SizedBox(height: 32),
        _labeledField(
          label: 'Full Name',
          child: TextFormField(
            controller: c.fullNameController,
            style: _fieldStyle(),
            inputFormatters: [LengthLimitingTextInputFormatter(30)],
            cursorColor: AppColor.primaryColor,
            textInputAction: TextInputAction.next,
            decoration: _boxedDecoration(
              hintText: 'Enter your full name',
              prefix: SvgPicture.asset(
                ProjectImages.fullNameIcon,
                width: 16,
                height: 16,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _labeledField(
          label: 'Phone Number',
          child: TextFormField(
            controller: c.phoneController,
            style: _fieldStyle(),
            cursorColor: AppColor.primaryColor,
            keyboardType: TextInputType.phone,
            inputFormatters: [LengthLimitingTextInputFormatter(12)],
            textInputAction: TextInputAction.next,
            decoration: _boxedDecoration(
              hintText: 'Enter your phone number',
              prefix: SvgPicture.asset(
                ProjectImages.call,
                width: 18,
                height: 18,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _labeledField(
          label: 'City',
          child: TextFormField(
            controller: c.cityController,
            style: _fieldStyle(),
            cursorColor: AppColor.primaryColor,
            inputFormatters: [LengthLimitingTextInputFormatter(15)],
            textInputAction: TextInputAction.next,
            decoration: _boxedDecoration(
              hintText: 'Enter your city',
              prefix: SvgPicture.asset(
                ProjectImages.city,
                width: 20,
                height: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _labeledField(
          label: 'About you (Optional)',
          child: TextFormField(
            controller: c.aboutController,
            style: _fieldStyle(),
            cursorColor: AppColor.primaryColor,
            maxLines: 5,
            minLines: 4,
            maxLength: PersonalInfoController.aboutMaxLength,
            textInputAction: TextInputAction.newline,
            decoration: _boxedDecoration(
              hintText:
                  'Tell us a little about yourself or your property business...',
              prefix: null,
            ).copyWith(alignLabelWithHint: true, counterText: ''),
            buildCounter:
                (
                  BuildContext context, {
                  required int currentLength,
                  required bool isFocused,
                  required int? maxLength,
                }) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '$currentLength/${PersonalInfoController.aboutMaxLength}',
                        style: TextStyle(
                          color: AppColor.greyColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildBusinessInfoStep(PersonalInfoController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Tell us about your Property business',
            style: TextStyle(
              color: AppColor.textColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'This helps tenant trust you and your listings.',
            style: TextStyle(
              color: AppColor.textColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _labeledField(
          label: 'Business / Display Name',
          child: TextFormField(
            controller: c.businessNameController,
            style: _fieldStyle(),
            cursorColor: AppColor.primaryColor,
            textInputAction: TextInputAction.done,
            decoration: _boxedDecoration(
              hintText: 'Enter your business or display',
              prefix: SvgPicture.asset(
                ProjectImages.business,
                width: 16,
                height: 16,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _labeledField(
          label: 'Business Type',
          child:
          _dropdownFieldNew(
            controller: c,
            hint: 'Select Business Type',
            prefix: SvgPicture.asset(
              ProjectImages.businessType,
              width: 16,
              height: 16,
            ),
            items: c.businessTypes.map((e) => e.name ?? "").toList(),
            selected: c.selectedBusinessType,
            onChanged: (value) {
              if (value == null) return;

              c.selectedBusinessType.value = value;

              final selectedItem = c.businessTypes.firstWhere(
                    (e) => e.name == value,
              );

              c.selectedBusinessTypeId.value = selectedItem.id;
              print(c.selectedBusinessTypeId.value);
            },
          )
          /*_dropdownFieldNew(
            controller: c,
            hint: 'Select Business Type',
            prefix: SvgPicture.asset(
              ProjectImages.businessType,
              width: 16,
              height: 16,
            ),
            items: c.businessTypes
                .map((e) => e.name ?? "")
                .toList(),
            // items: PersonalInfoController.businessTypes,
            // selected: c.selectedBusinessType,
            // selected: c.selectedBusinessType,
              onChanged: (value) {

                c.selectedBusinessType.value = value;

                final selectedItem = c.businessTypes.firstWhere(
                      (e) => e.name == value,
                );

                c.selectedBusinessTypeId.value =
                    selectedItem.id;

              }
          ),*/
        ),
        const SizedBox(height: 6),
        Text(
          'Choose the option that best describes your business.',
          style: TextStyle(
            color: AppColor.greyColor,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        _labeledField(
          label: 'Years in Property Business',
          child: _dropdownFieldNew(
            controller: c,
            hint: 'Select Years of Experience',
            prefix: SvgPicture.asset(
              ProjectImages.businessYear,
              width: 16,
              height: 16,
            ),
            items: PersonalInfoController.yearsInBusiness,
            selected: c.selectedYearsExperience,
            onChanged: (value) {
              if (value == null) return;
              c.selectedYearsExperience.value = value;
              // c.selectedBusinessType.value = value;
              //
              // final selectedItem = c.businessTypes.firstWhere(
              //       (e) => e.name == value,
              // );
              //
              // c.selectedBusinessTypeId.value = selectedItem.id;
              debugPrint(c.selectedYearsExperience.value);
            },
          ),
        ),
        const SizedBox(height: 20),
        _labeledField(
          label: 'Number of Properties You Manage (Optional)',
          child: _dropdownFieldNew(
            controller: c,
            hint: 'Select Number of Properties',
            prefix: SvgPicture.asset(ProjectImages.city, width: 16, height: 16),
            items: PersonalInfoController.propertyCounts,
            onChanged: (value) {
              if (value == null) return;
              c.selectedPropertyCount.value = value;
              // c.selectedBusinessType.value = value;
              //
              // final selectedItem = c.businessTypes.firstWhere(
              //       (e) => e.name == value,
              // );
              //
              // c.selectedBusinessTypeId.value = selectedItem.id;
              debugPrint(c.selectedPropertyCount.value);
            },
            selected: c.selectedPropertyCount,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'This helps tenants understand the scale of your business',
          style: TextStyle(
            color: AppColor.greyColor,
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildBottomActions(PersonalInfoController c) {
    if (c.isLoading.value) {
      return Center(
        child: CircularProgressIndicator(
          color: AppColor.primaryColor,
          strokeWidth: 3,
        ),
      );
    }

    if (c.currentStepIndex.value == 2 && c.isVerificationSubmitted.value) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CommonButton(title: 'Go to Dashboard', onTap: c.goToDashboard),
          const SizedBox(height: 12),
          TextButton(
            onPressed: (){},
            // onPressed: c.contactSupport,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Need Help? Contact Support',
              style: GoogleFonts.poppins(
                color: AppColor.primaryColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    if (c.currentStepIndex.value == 2) {
      return Opacity(
        opacity: c.bothDocumentsUploaded ? 1 : 0.5,
        child: CommonButton(
          title: 'Submit for Verification',
          onTap: c.bothDocumentsUploaded  ? c.submitVerification : () {},
        ),
      );
    }

    return CommonButton(title: 'Continue', onTap: c.onContinue);
  }

  Widget _buildVerificationStep(PersonalInfoController c) {
    return Obx(() {
      if (c.isVerificationSubmitted.value) {
        return _buildVerificationSuccess(c);
      }
      return _buildVerificationUpload(c);
    });
  }

  Widget _buildVerificationUpload(PersonalInfoController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Verify Your Account',
            style: TextStyle(
              color: AppColor.textColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Submit your documents to get verified.',
            style: TextStyle(
              color: AppColor.textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Upload Required Documents *',
          style: TextStyle(
            color: AppColor.blackColor,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        _documentCard(
          controller: c,
          document: VerificationDocument.governmentId,
          title: 'Government ID',
          description:
              "Upload a clear photo of your government issued ID (Passport, Driver's License, or National ID))",
          img: ProjectImages.govermentId,
        ),
        const SizedBox(height: 16),
        _documentCard(
          controller: c,
          document: VerificationDocument.proofOfAddress,
          title: 'Proof of Address',
          description:
              'Upload a recent document that shows your name and address (Utility bill, Bank Statement, etc)',
          img: ProjectImages.proofAddress,
        ),
        const SizedBox(height: 32),
        // ===== STRIPE CONNECT CARD (NAYA ADDITION) =====
        Text(
          'Payment Setup',
          style: TextStyle(
            color: AppColor.blackColor,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Connect your bank account to start receiving rent payments.',
          style: TextStyle(
            color: AppColor.greyColor,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        _stripeConnectCard(c),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildVerificationSuccess(PersonalInfoController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Your verification request has been submitted!',
            style: TextStyle(
              color: AppColor.textColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            "Thank you! We're reviewing your documents. You'll receive an update within 1-2 business day",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColor.textColor,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _documentCard(
          controller: c,
          document: VerificationDocument.governmentId,
          title: 'Government ID',
          description: '',
          img: ProjectImages.govermentId,
          submitted: true,
        ),
        const SizedBox(height: 16),
        _documentCard(
          controller: c,
          document: VerificationDocument.proofOfAddress,
          title: 'Proof of Address',
          description: '',
          img: ProjectImages.proofAddress,
          submitted: true,
        ),

      ],
    );
  }

  Widget _stripeConnectCard(PersonalInfoController c) {
    return Obx(() {
      // final connected = false;
      final RxString connected = c.isStripeConnected;
      final loading = c.isStripeLoading.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: AppColor.greyColor.withOpacity(0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xffF4F8FE),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Padding(
                padding: EdgeInsets.all(10.0),
                child: Icon(Icons.account_balance_outlined, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Stripe Account',
                        style: TextStyle(
                          color: AppColor.textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (connected.value=='success') ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xffF4F8FE),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Verified',
                            style: TextStyle(
                              color: AppColor.primaryColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    connected.value=='success'
                        ? 'You are ready to receive payouts.'
                        : c.stripeOnboardingInProgress.value
                        ? 'Verification pending — tap to check status.'
                        : 'Not connected yet.',
                    style: TextStyle(
                      color: AppColor.textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (loading)
               SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 3,color: AppColor.primaryColor,),
              )
            else if (connected.value=='success')
              const Icon(Icons.check_circle, color: Colors.green, size: 22)
            else
              InkWell(
                onTap: c.stripeOnboardingInProgress.value
                    ? () => c.checkStripeStatus(showFeedback: true)
                    : c.startStripeOnboarding,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    c.stripeOnboardingInProgress.value
                        ? 'Check Status'
                        : 'Connect',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _documentCard({
    required PersonalInfoController controller,
    required VerificationDocument document,
    required String title,
    required String description,
    required String img,
    bool submitted = false,
  }) {
    return Obx(() {
      final isUploaded = document == VerificationDocument.governmentId
          ? controller.governmentIdPath.value != null
          : controller.proofOfAddressPath.value != null;

      return Container(
        padding: EdgeInsets.symmetric(horizontal: 15,vertical: 15),
        // padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: AppColor.greyColor.withOpacity(0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xffF4F8FE),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: SvgPicture.asset(img, height: 20, width: 20),
              ),
              // Icon(icon, color: AppColor.primaryColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: AppColor.textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (submitted) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xffF4F8FE),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Submitted',
                            style: TextStyle(
                              color: AppColor.primaryColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    submitted ? controller.formattedSubmittedDate : description,
                    style: TextStyle(
                      color: submitted
                          ? AppColor.textColor
                          : AppColor.textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (submitted)
              SvgPicture.asset(
                ProjectImages.selectLogin,
                width: 21,
                height: 21,
              )
            else
              GestureDetector(
                // onTap: () => controller.pickDocument(document),
                child: isUploaded
                    ?
                      // Container(
                      //   width: 56,
                      //   height: 56,
                      //   decoration: BoxDecoration(
                      //     color: AppColor.whiteColor,
                      //     borderRadius: BorderRadius.circular(8),
                      //     border: Border.all(
                      //       color: AppColor.primaryColor,
                      //       width: 1.5,
                      //     ),
                      //   ),
                      //   child: Column(
                      //     mainAxisAlignment: MainAxisAlignment.center,
                      //     children: [
                      //       Icon(
                      //         isUploaded ? Icons.check_circle_outline : Icons.file_upload_outlined,
                      //         color: AppColor.primaryColor,
                      //         size: 20,
                      //       ),
                      //       const SizedBox(height: 2),
                      //       Text(
                      //         isUploaded ? 'Done' : 'Upload',
                      //         style: TextStyle(
                      //           color: AppColor.primaryColor,
                      //           fontSize: 10,
                      //           fontWeight: FontWeight.w600,
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // )
                      SvgPicture.asset(
                        ProjectImages.selectLogin,
                        width: 21,
                        height: 21,
                      )
                    : InkWell(
                        onTap: () {
                          controller.pickDocument(document);
                        },
                        child: SvgPicture.asset(
                          ProjectImages.upload,
                          width: 50,
                          height: 38,
                          fit: BoxFit.fill,
                        ),
                      ),
              ),
          ],
        ),
      );
    });
  }

  Widget _dropdownField({
    required PersonalInfoController controller,
    required String hint,
    required Widget prefix,
    required List<String> items,
    required RxnString selected,
  }) {
    return Obx(() {
      return DropdownButtonFormField<String>(
        value: selected.value,
        hint: Text(
          hint,
          style: TextStyle(
            color: AppColor.greyColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        isExpanded: true,
        icon: Icon(Icons.keyboard_arrow_down, color: AppColor.greyColor),
        style: _fieldStyle(),
        decoration: _boxedDecoration(hintText: hint, prefix: prefix),
        items: items
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: _fieldStyle(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: (value) => (){
          selected.value = value;
          print(value);
        },
      );
    });
  }

  Widget _dropdownFieldNew({
    required PersonalInfoController controller,
    required String hint,
    required Widget prefix,
    required List<String> items,
    required RxnString selected,
    required ValueChanged<String?> onChanged,
  }) {
    return Obx(() {
      return DropdownButtonFormField<String>(
        value: selected.value,
        hint: Text(
          hint,
          style: TextStyle(
            color: AppColor.greyColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        isExpanded: true,
        icon: Icon(Icons.keyboard_arrow_down, color: AppColor.greyColor),
        style: _fieldStyle(),
        decoration: _boxedDecoration(hintText: hint, prefix: prefix),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: _fieldStyle(),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: onChanged,
      );
    });
  }
  /*  Widget _dropdownFieldNew({
    required PersonalInfoController controller,
    required String hint,
    required Widget prefix,
    required List<String> items,
    required RxnString selected,
    required void  onChanged,
  }) {
    return Obx(() {
      return DropdownButtonFormField<String>(
        value: selected.value,
        hint: Text(
          hint,
          style: TextStyle(
            color: AppColor.greyColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        isExpanded: true,
        icon: Icon(Icons.keyboard_arrow_down, color: AppColor.greyColor),
        style: _fieldStyle(),
        decoration: _boxedDecoration(hintText: hint, prefix: prefix),
        items: items
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: _fieldStyle(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: onChanged?,
      );
    });
  }*/

  /// When you add `landlord_onboarding_header.png` under `assets/images/`, it shows here.
  Widget _optionalStepArt() {
    return Image.asset(
      ProjectImages.landlordOnboardingHeader,
      height: 120,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }

  TextStyle _fieldStyle() => TextStyle(
    color: AppColor.textColor,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  Widget _labeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColor.blackColor,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  InputDecoration _boxedDecoration({required String hintText, Widget? prefix}) {
    final borderColor = AppColor.greyColor.withOpacity(0.45);
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: AppColor.greyColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: prefix != null
          ? Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: prefix,
            )
          : null,
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: true,
      fillColor: AppColor.whiteColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
      ),
    );
  }

  Widget _profilePhotoBlock(PersonalInfoController c) {
    return Column(
      children: [
        GestureDetector(
          onTap: c.pickProfilePhoto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Obx(() {
                final path = c.profileImagePath.value;
                return Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Color(0xffEEF4FE),
                    // color: _lightBlueCircle,editIcon.svg
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColor.primaryColor, width: 1),
                  ),
                  child: path != null && File(path).existsSync()
                      ? ClipOval(
                          child: Image.file(
                            File(path),
                            fit: BoxFit.cover,
                            width: 120,
                            height: 120,
                          ),
                        )
                      : Icon(
                          Icons.photo_camera_outlined,
                          size: 44,
                          color: AppColor.primaryColor,
                        ),
                );
              }),
              Positioned(
                right: -2,
                bottom: -2,
                child: GestureDetector(
                  onTap: c.pickProfilePhoto,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColor.whiteColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: SvgPicture.asset(
                        ProjectImages.edit,
                        width: 15,
                        height: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Upload Profile Photo',
          style: TextStyle(
            color: AppColor.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'JPG, PNG or WebP. Max size 5 MB',
          style: TextStyle(
            color: AppColor.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

const Color _kStepConnectorInactive = Color(0xffB8BABE);
// const Color _kStepConnectorInactive = Color(0xffE5E7EB);

class _LandlordStepper extends StatelessWidget {
  const _LandlordStepper({required this.currentIndex});

  final int currentIndex;

  /// Connector after circle `segmentIndex` (0 = between circle 0 and 1) is primary when `currentIndex >= segmentIndex`.
  /// Pass [segmentIndex] null for short leading / trailing stubs (always grey).
  Color _connectorColor(int? segmentIndex) {
    if (segmentIndex == null) return _kStepConnectorInactive;
    return currentIndex >= segmentIndex
        ? AppColor.primaryColor
        : _kStepConnectorInactive;
  }

  Widget _connectorBar(double width, int? segmentIndex) {
    return Container(
      width: width,
      height: 2,
      color: _connectorColor(segmentIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // _connectorBar(16, null),
            _circle(0, '1'),
            _connectorBar(100, 0),
            _circle(1, '2'),
            _connectorBar(100, 1),
            _circle(2, '3'),
            // _connectorBar(16, null),
          ],
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stepLabel(0),
              _stepLabel(1),
              _stepLabel(2),
            ],
          ),
        ),
      ],
    );
  }

  Widget _circle(int index, String number) {
    final active = index <= currentIndex;
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? AppColor.primaryColor : _kStepConnectorInactive,
        shape: BoxShape.circle,
      ),
      child: Text(
        number,
        style: TextStyle(
          color: AppColor.whiteColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _stepLabel(int index) {
    final active = index == currentIndex;
    return Text(
      PersonalInfoController.stepLabels[index],
      textAlign: TextAlign.center,
      style: TextStyle(
        color: active ? AppColor.primaryColor : AppColor.greyColor,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
