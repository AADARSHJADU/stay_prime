import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/filter/controller/tenant_filter_controller.dart';
import 'package:stay_prime/tenant_flow/widgets/tenant_design_calendar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../landlord_flow/add_listing/model/property_type_model.dart';

class TenantFilterScreen extends StatelessWidget {
  TenantFilterScreen({super.key});

  final TenantFilterController controller = Get.put(TenantFilterController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18,
          ),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text(
          'Filters',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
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
                  _bgShadow(
                    Column(
                      children: [
                        _sectionTitle('Location', ProjectImages.location),
                        const SizedBox(height: 8),
                        _locationField(controller),
                        const SizedBox(height: 15),
                        // Center(
                        //   child: _outlineBtn(
                        //     'Use Current Location',
                        //     Icons.my_location,
                        //     () {},
                        //   ),
                        // ),
                        Center(
                          child: Obx(
                            () => _outlineBtn(
                              controller.isLoadingLocation.value
                                  ? 'Fetching Location...'
                                  : 'Use Current Location',
                              Icons.my_location,
                              () {
                                controller.getCurrentLocation();
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _bgShadow(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(
                          'Price Range (Per month)',
                          ProjectImages.priceRange,
                        ),
                        Obx(
                          () => RangeSlider(
                            values: RangeValues(
                              controller.minPrice.value,
                              controller.maxPrice.value,
                            ),
                            min: TenantFilterController.priceMin,
                            max: TenantFilterController.priceMax,
                            // min: 200,
                            // max: 3000,
                            activeColor: AppColor.primaryColor,
                            onChanged: (v) {
                              controller.minPrice.value = v.start;
                              controller.maxPrice.value = v.end;
                            },
                          ),
                        ),
                        Obx(
                          () => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'XAF ${controller.minPrice.value.toInt()}',
                                style: _labelStyle(),
                              ),
                              Text(
                                'XAF ${controller.maxPrice.value.toInt()}',
                                style: _labelStyle(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: TenantFilterController.priceChips
                              .map(
                                (c) => Obx(
                                  () => _chip(
                                    c,
                                    controller.selectedPriceChip.value == c,
                                    () => controller.selectPriceChip(c),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _bgShadow(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(
                          'Property Type',
                          ProjectImages.propertyType,
                        ),
                        const SizedBox(height: 8),
                        // SizedBox(
                        //   height: 70,
                        //   child: Obx((){
                        //     return ListView.separated(
                        //       scrollDirection: Axis.horizontal,
                        //       itemCount: TenantFilterController.propertyTypesNew.length,
                        //       separatorBuilder: (_, _) =>
                        //       const SizedBox(width: 10),
                        //       itemBuilder: (_, i) {
                        //         final t = TenantFilterController.propertyTypesNew[i];
                        //         return _propertyTypeCard(
                        //             controller,
                        //             t,
                        //             controller.selectedPropertyTypeId.value == t.id,
                        //           // t,
                        //           // controller.selectedPropertyType.value == t,
                        //         );
                        //       },
                        //     );
                        //   }),
                        // ),
                        // const SizedBox(height: 8),
                        // Controller mein
                        Obx(() {
                          if (TenantFilterController.propertyTypesNew.isEmpty) {
                            return  Center(child: CircularProgressIndicator(
                              color: AppColor.primaryColor,strokeWidth: 3,));
                          }
                          return SizedBox(
                            height: 70,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: TenantFilterController.propertyTypesNew.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (_, i) {
                                final t = TenantFilterController.propertyTypesNew[i];
                                return Obx(() => _propertyTypeCard(
                                  controller,
                                  t,
                                  controller.selectedPropertyTypeId.value == t.id,
                                ));
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _bgShadow(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(
                          'Room Details',
                          ProjectImages.roomDetails,
                        ),
                        const SizedBox(height: 5),
                        Text('Bedrooms', style: _subLabel()),
                        const SizedBox(height: 8),
                        Obx(
                          () => Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: TenantFilterController.bedrooms
                                .map(
                                  (b) => _chip(
                                    b,
                                    controller.selectedBedroom.value == b,
                                    () => controller.selectedBedroom.value = b,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Bathrooms', style: _subLabel()),
                        const SizedBox(height: 8),
                        Obx(
                          () => Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: TenantFilterController.bathrooms
                                .map(
                                  (b) => _chip(
                                    b,
                                    controller.selectedBathroom.value == b,
                                    () => controller.selectedBathroom.value = b,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _bgShadow(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(
                          'Furnishing Status',
                          ProjectImages.furnished,
                        ),
                        const SizedBox(height: 10),
                        Obx(
                          () => Wrap(
                            spacing: 8,
                            runSpacing: 10,
                            children: TenantFilterController.furnishing
                                .map(
                                  (f) => _chip(
                                    f,
                                    controller.selectedFurnishing.value == f,
                                    () =>
                                        controller.selectedFurnishing.value = f,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _bgShadow(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Availability', ProjectImages.shortDay),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: _availableFromField(controller)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Obx(
                                () => _dropdown(
                                  'Duration',
                                  controller.selectedDuration.value,
                                  TenantFilterController.durations,
                                  (v) => controller.selectedDuration.value = v!,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Obx(() {
                          if (!controller.showAvailabilityCalendar.value) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: TenantDesignCalendar(
                              focusedMonth: controller.calendarMonth.value,
                              selectedDate: controller.availableFrom.value,
                              onDaySelected: controller.selectAvailableDate,
                              onMonthChanged: (m) =>
                                  controller.calendarMonth.value = m,
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _bgShadow(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('Amenities', ProjectImages.amenities),
                        const SizedBox(height: 10),
                        Obx(
                              () => Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: TenantFilterController.amentiesNew.map((a) {
                                  return Obx(() {
                                    final isSelected = controller.selectedAmenitiesNew.contains(a.id);
                                    return _chip(
                                      a.name ?? '',
                                      isSelected,
                                          () => controller.toggleAmenityNew(a.id ?? 0),
                                    );
                                  });
                                }).toList(),
                              ),
                        ),
                        // Obx(
                        //   () => Wrap(
                        //     spacing: 8,
                        //     runSpacing: 8,
                        //     children: TenantFilterController.amenities
                        //         .map(
                        //           (a) => _chip(
                        //             a,
                        //             controller.selectedAmenities.contains(a),
                        //             () => controller.toggleAmenity(a),
                        //           ),
                        //         )
                        //         .toList(),
                        //   ),
                        // ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _bgShadow(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(
                          'Listing Type',
                          ProjectImages.listingType,
                        ),
                        SizedBox(height: 13),
                        // Obx(
                        //   () => Wrap(
                        //     spacing: 8,
                        //     runSpacing: 10,
                        //     children: TenantFilterController.listingTypesNew
                        //         .map(
                        //           (t) => _chip(
                        //             t,
                        //             controller.selectedListingTypes.contains(t),
                        //             () => controller.toggleListingType(t),
                        //           ),
                        //         )
                        //         .toList(),
                        //   ),
                        // ),
                        Obx(
                              () => Wrap(
                            spacing: 8,
                            runSpacing: 10,
                            children: TenantFilterController.listingTypesNew.map((item) {
                              return _chip(
                                item.name ?? '',
                                controller.selectedListingTypeId.value == item.id,
                                    () => controller.toggleListingType(item.id!),
                              );
                            }).toList(),
                          ),
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // _bgShadow(
                  //   Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       _sectionTitle(
                  //         'Contact Preference',
                  //         ProjectImages.contactPreference,
                  //       ),
                  //       SizedBox(height: 10),
                  //       Container(
                  //         width: 240,
                  //         padding: EdgeInsets.symmetric(
                  //           horizontal: 20,
                  //           vertical: 15,
                  //         ),
                  //         decoration: BoxDecoration(
                  //           color: AppColor.whiteColor,
                  //           borderRadius: BorderRadius.circular(6),
                  //           boxShadow: [
                  //             BoxShadow(
                  //               color: Colors.black54.withOpacity(0.2),
                  //               blurRadius: 3,
                  //               offset: const Offset(0, 2),
                  //             ),
                  //           ],
                  //         ),
                  //         child: Row(
                  //           children: [
                  //             SvgPicture.asset(
                  //               ProjectImages.msgBottom,
                  //               width: 16,
                  //               height: 16,
                  //               color: AppColor.primaryColor,
                  //             ),
                  //             SizedBox(width: 10),
                  //             Text(
                  //               "Show only with Chat Available",
                  //               style: TextStyle(
                  //                 color: AppColor.blackColor,
                  //                 fontWeight: FontWeight.w600,
                  //                 fontSize: 10,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //       SizedBox(height: 8),
                  //       Container(
                  //         width: 240,
                  //         padding: EdgeInsets.symmetric(
                  //           horizontal: 20,
                  //           vertical: 15,
                  //         ),
                  //         decoration: BoxDecoration(
                  //           color: AppColor.whiteColor,
                  //           borderRadius: BorderRadius.circular(6),
                  //           boxShadow: [
                  //             BoxShadow(
                  //               color: Colors.black54.withOpacity(0.2),
                  //               blurRadius: 3,
                  //               offset: const Offset(0, 2),
                  //             ),
                  //           ],
                  //         ),
                  //         child: Row(
                  //           children: [
                  //             SvgPicture.asset(
                  //               ProjectImages.call,
                  //               width: 16,
                  //               height: 16,
                  //               color: AppColor.primaryColor,
                  //             ),
                  //             SizedBox(width: 10),
                  //             Text(
                  //               "Show only with Phone Available",
                  //               style: TextStyle(
                  //                 color: AppColor.blackColor,
                  //                 fontWeight: FontWeight.w600,
                  //                 fontSize: 10,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //       SizedBox(height: 8),
                  //     ],
                  //   ),
                  // ),
                  // Obx(
                  //   () => _contactRow(
                  //     'Show only with Chat Available',
                  //     Icons.chat_bubble_outline,
                  //     controller.chatAvailable.value,
                  //     (v) => controller.chatAvailable.value = v,
                  //   ),
                  // ),
                  // Obx(
                  //   () => _contactRow(
                  //     'Show only with Phone Available',
                  //     Icons.phone_outlined,
                  //     controller.phoneAvailable.value,
                  //     (v) => controller.phoneAvailable.value = v,
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: controller.resetFilters,
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      side: BorderSide(color: AppColor.primaryColor),
                      minimumSize: const Size(0, 50),
                    ),
                    child: Text(
                      'Reset',
                      style: GoogleFonts.poppins(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: CommonButton(
                    title: 'Apply',
                    onTap: controller.applyFilters,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t, String img) => Row(
    children: [
      SvgPicture.asset(
        img,
        width: 18,
        height: 18,
        color: AppColor.primaryColor,
      ),
      SizedBox(width: 10),
      Text(
        t,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColor.textColor,
        ),
      ),
    ],
  );
  TextStyle _labelStyle() =>
      GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600);
  TextStyle _subLabel() => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColor.textColor,
  );

  Widget _bgShadow(Widget child) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _locationField(TenantFilterController c) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColor.whiteColor,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black54.withOpacity(0.1),
                    blurRadius: 6,
                    offset: Offset(5, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: c.locationController,
                style: GoogleFonts.poppins(
                  color: Color(0xff676767),
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search,
                    color: Color(0xff676767),
                    size: 25,
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: InkWell(
                      onTap: () {
                        c.locationController.clear();
                      },
                      child: SvgPicture.asset(ProjectImages.close),
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 15,
                  ),
                  hintText: 'Enter Location...',
                  hintStyle: GoogleFonts.poppins(
                    color: Color(0xff676767),
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _outlineBtn(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        width: 170,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.primaryColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColor.primaryColor, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppColor.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          // color: selected
          //     ? AppColor.primaryColor.withOpacity(0.1)
          //     : Colors.white,
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(2),
          boxShadow: [
            BoxShadow(
              color: Colors.black54.withOpacity(0.2),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: selected ? AppColor.primaryColor : AppColor.whiteColor,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: selected ? AppColor.primaryColor : AppColor.blackColor,
          ),
        ),
      ),
    );
  }

  Widget _propertyTypeCard(
    TenantFilterController c,
      PropertyTypeDataModel item,
    bool selected,
  ) {
    return GestureDetector(
      onTap: () {
        c.selectedPropertyTypeId.value = item.id;
      },
      // onTap: () => c.selectedPropertyType.value = item.name.toString(),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 60,
            // padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: AppColor.whiteColor,
              border: Border.all(
                color: selected ? AppColor.primaryColor : AppColor.whiteColor,
                width: 1,
                // width: selected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54.withOpacity(0.1),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

               /* SvgPicture.network(
                  item.icon.toString(),
                  width: 15,
                  height: 15,
                  color: selected ? AppColor.primaryColor : AppColor.textColor,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.error, size: 25);
                  },
                ),*/
                (item.icon?.startsWith('http') ?? false)
                    ? SvgPicture.network(
                  item.icon!,
                  width: 15,
                  height: 15,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.image_not_supported_outlined,
                    size: 15,
                  ),
                )
                    : const Icon(
                  Icons.image_not_supported_outlined,
                  size: 15,
                ),
                // type == "Rooms"
                //     ? SvgPicture.asset(
                //         ProjectImages.room,
                //         width: 12,
                //         height: 12,
                //         color: selected
                //             ? AppColor.primaryColor
                //             : AppColor.blackColor,
                //       )
                //     : type == "Apartment"
                //     ? SvgPicture.asset(
                //         ProjectImages.apartment,
                //         width: 12,
                //         height: 12,
                //         color: selected
                //             ? AppColor.primaryColor
                //             : AppColor.blackColor,
                //       )
                //     : type == "House"
                //     ? SvgPicture.asset(
                //         ProjectImages.house,
                //         width: 12,
                //         height: 12,
                //         color: selected
                //             ? AppColor.primaryColor
                //             : AppColor.blackColor,
                //       )
                //     : type == "Short Stay"
                //     ? SvgPicture.asset(
                //         ProjectImages.shortDay,
                //         width: 12,
                //         height: 12,
                //         color: selected
                //             ? AppColor.primaryColor
                //             : AppColor.blackColor,
                //       )
                //     : SvgPicture.asset(
                //         ProjectImages.pgShared,
                //         width: 12,
                //         height: 12,
                //         color: selected
                //             ? AppColor.primaryColor
                //             : AppColor.blackColor,
                //       ),
                // Icon(
                //   Icons.home_work_outlined,
                //   color: selected ? AppColor.primaryColor : AppColor.textColor,
                //   size: 24,
                // ),
                const SizedBox(height: 6),
                Text(
                  item.name.toString(),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _availableFromField(TenantFilterController c) {
    return Obx(
      () => InkWell(
        onTap: () => c.showAvailabilityCalendar.toggle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Available From",
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColor.blackColor,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 8),
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                // border: Border.all(color: const Color(0xffE5E7EB)),
                color: AppColor.whiteColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black54.withOpacity(0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
                borderRadius: BorderRadius.circular(2),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    ProjectImages.shortDay,
                    height: 12,
                    width: 12,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c.availableFrom.value == null
                          ? 'Available From'
                          : '${c.availableFrom.value!.day} ${_month(c.availableFrom.value!.month)} ${c.availableFrom.value!.year}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColor.blackColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  // Icon(
                  //   Icons.calendar_today_outlined,
                  //   color: AppColor.primaryColor,
                  //   size: 18,
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown(
    String hint,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Duration",
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColor.blackColor,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          // padding: const EdgeInsets.symmetric(horizontal: 12),
          // decoration: BoxDecoration(
          //   border: Border.all(color: const Color(0xffE5E7EB)),
          //   borderRadius: BorderRadius.circular(10),
          // ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            // border: Border.all(color: const Color(0xffE5E7EB)),
            color: AppColor.whiteColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black54.withOpacity(0.2),
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
            borderRadius: BorderRadius.circular(2),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              icon: Icon(
                Icons.keyboard_arrow_down,
                size: 25,
                color: AppColor.blackColor,
              ),
              value: value.isEmpty ? null : value,
              // value: value,
              isExpanded: true,
              items: items
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                        i,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColor.blackColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  // Widget _contactRow(
  //   String label,
  //   IconData icon,
  //   bool value,
  //   ValueChanged<bool> onChanged,
  // ) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 10),
  //     child: Row(
  //       children: [
  //         Icon(icon, color: AppColor.primaryColor, size: 20),
  //         const SizedBox(width: 10),
  //         Expanded(
  //           child: Text(
  //             label,
  //             style: GoogleFonts.poppins(
  //               fontSize: 12,
  //               fontWeight: FontWeight.w500,
  //             ),
  //           ),
  //         ),
  //         Switch(
  //           value: value,
  //           onChanged: onChanged,
  //           activeColor: AppColor.primaryColor,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  String _month(int m) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[m - 1];
  }
}
