import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_location_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_app_bar.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_form_styles.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

class AddListingLocationScreen extends StatefulWidget {
  AddListingLocationScreen({super.key});

  @override
  State<AddListingLocationScreen> createState() => _AddListingLocationScreenState();
}

class _AddListingLocationScreenState extends State<AddListingLocationScreen> {
  late final AddListingLocationController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AddListingLocationController>()
        ? Get.find<AddListingLocationController>()
        : Get.put(AddListingLocationController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: addListingAppBar('Location'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Property Location', style: addListingHeadingStyle()),
                  const SizedBox(height: 6),
                  Text(
                    'Add the address and exact location of your property.',
                    style: addListingSubheadingStyle(),
                  ),
                  const SizedBox(height: 20),
                  Text('Select on map', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 10),
                  _mapSection(controller),
                  const SizedBox(height: 20),
                  Text('Address Details', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 12),
                  addListingLabeledField(
                    label: 'Address Line 1',
                    child: TextField(
                      controller: controller.addressLine1Controller,
                      style: addListingFieldStyle(),
                      decoration: addListingInputDecoration(hint: 'Enter Address Line 1'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  addListingLabeledField(
                    label: 'Address Line 2',
                    optionalTag: '(Optional)',
                    child: TextField(
                      controller: controller.addressLine2Controller,
                      style: addListingFieldStyle(),
                      decoration: addListingInputDecoration(hint: 'Enter Address Line 2'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: addListingLabeledField(
                          label: 'City',
                          child: TextField(
                            controller: controller.cityController,
                            style: addListingFieldStyle(),
                            decoration: addListingInputDecoration(
                              hint: 'Enter City',
                              prefix: SvgPicture.asset(
                                ProjectImages.location,
                                width: 16,
                                height: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: addListingLabeledField(
                          label: 'State',
                          child: Obx(
                            () => DropdownButtonFormField<String>(
                              value: controller.selectedState.value,
                              isExpanded: true,
                              icon: Icon(Icons.keyboard_arrow_down, color: AppColor.greyColor),
                              style: addListingFieldStyle(),
                              decoration: addListingInputDecoration(),
                              items: AddListingLocationController.states
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) controller.selectedState.value = v;
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: addListingLabeledField(
                          label: 'Pincode',
                          child: TextField(
                            controller: controller.pincodeController,
                            style: addListingFieldStyle(),
                            keyboardType: TextInputType.number,
                            decoration: addListingInputDecoration(hint: 'Enter Pincode'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: addListingLabeledField(
                          label: 'Country',
                          child: Obx(
                            () => DropdownButtonFormField<String>(
                              value: controller.selectedCountry.value,
                              isExpanded: true,
                              icon: Icon(Icons.keyboard_arrow_down, color: AppColor.greyColor),
                              style: addListingFieldStyle(),
                              decoration: addListingInputDecoration(),
                              items: AddListingLocationController.countries
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) controller.selectedCountry.value = v;
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _infoBanner(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: CommonButton(title: 'Next', onTap: controller.onNext),
          ),
        ],
      ),
    );
  }

  Widget _mapSection(AddListingLocationController c) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 180,
        child: Obx(
          () => FlutterMap(
            options: MapOptions(
              initialCenter: c.mapPosition.value,
              initialZoom: 14,
              onTap: (_, point) => c.onMapTap(point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.stayprime.stay_prime',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: c.mapPosition.value,
                    width: 40,
                    height: 40,
                    child: Icon(Icons.location_on, color: AppColor.primaryColor, size: 40),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xffF3F6FE),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(ProjectImages.info,width: 20,height: 20,),
          // Icon(Icons.info_outline, color: AppColor.primaryColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Make sure the pin on the map is accurate.',
                  style: addListingSubheadingStyle().copyWith(color: AppColor.blackColor),
                ),
                Text(
                  'This helps tenants find your property easily.',
                  style:GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    // height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
