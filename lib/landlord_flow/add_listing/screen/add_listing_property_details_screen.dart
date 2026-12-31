import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_property_details_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_app_bar.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_form_styles.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

class AddListingPropertyDetailsScreen extends StatefulWidget {
  AddListingPropertyDetailsScreen({super.key});

  @override
  State<AddListingPropertyDetailsScreen> createState() =>
      _AddListingPropertyDetailsScreenState();
}

class _AddListingPropertyDetailsScreenState
    extends State<AddListingPropertyDetailsScreen> {
  late final AddListingPropertyDetailsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AddListingPropertyDetailsController>()
        ? Get.find<AddListingPropertyDetailsController>()
        : Get.put(AddListingPropertyDetailsController());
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: addListingAppBar('Property Details'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Property Details', style: addListingHeadingStyle()),
                  const SizedBox(height: 6),
                  Text(
                    'Provide the details and amenities of your property',
                    style: addListingSubheadingStyle(),
                  ),
                  const SizedBox(height: 20),
                  Text('Property Type Details', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 12),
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
                              () {
                                final bedroomList = controller.isSale
                                    ? AddListingPropertyDetailsController.saleBedrooms
                                    : AddListingPropertyDetailsController.bedrooms;
                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: bedroomList
                                      .map(
                                        (b) => _chip(
                                      b,
                                      controller.selectedBedroom.value == b,
                                          () => controller.selectedBedroom.value = b,
                                    ),
                                  )
                                      .toList(),
                                );
                              },
                        ),
                        const SizedBox(height: 12),
                        Text('Bathrooms', style: _subLabel()),
                        const SizedBox(height: 8),
                        Obx(
                              () {
                                final bathroomList = controller.isSale
                                    ? AddListingPropertyDetailsController.saleBathrooms
                                    : AddListingPropertyDetailsController.bathrooms;
                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: bathroomList
                                      .map(
                                        (b) => _chip(
                                      b,
                                      controller.selectedBathroom.value == b,
                                          () => controller.selectedBathroom.value = b,
                                    ),
                                  )
                                      .toList(),
                                );
                              },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  Obx(() => controller.isSale
                      ? const SizedBox.shrink()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            Text('Furnishing Status',
                                style: addListingSectionTitleStyle()),
                            const SizedBox(height: 12),
                            _furnishingRow(controller),
                          ],
                        )),
                  const SizedBox(height: 20),
                  addListingLabeledField(
                    label: 'Property Area',
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: controller.areaController,
                            style: GoogleFonts.poppins(
                              color: AppColor.blackColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            keyboardType: TextInputType.number,
                            decoration: addListingInputDecoration(hint: '120'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Obx(
                            () => DropdownButtonFormField<String>(
                              value: controller.areaUnit.value,
                              isExpanded: true,
                              icon: Icon(Icons.keyboard_arrow_down, color: Color(0xff808080)),
                              style: GoogleFonts.poppins(
                                color: AppColor.blackColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: addListingInputDecoration(),
                              items: AddListingPropertyDetailsController.areaUnits
                                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) controller.areaUnit.value = v;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() {
                    if (controller.isSale) {
                      return _saleDetailsSection(controller);
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        addListingLabeledField(
                          label: 'Rent Price',
                          child: Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: TextField(
                                  controller: controller.rentController,
                                  style: GoogleFonts.poppins(
                                    color: AppColor.blackColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  keyboardType: TextInputType.number,
                                  decoration: addListingInputDecoration(
                                    hint: 'XAF 85',
                                    suffix: Padding(
                                      padding: const EdgeInsets.only(top: 15),
                                      child: Text(
                                        'XAF ',
                                        style: addListingFieldStyle().copyWith(
                                          color: AppColor.blackColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Obx(
                                  () => DropdownButtonFormField<String>(
                                    value: controller.rentPeriod.value,
                                    isExpanded: true,
                                    icon: Icon(Icons.keyboard_arrow_down,
                                        color: Color(0xff808080)),
                                    style: GoogleFonts.poppins(
                                      color: AppColor.blackColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: addListingInputDecoration(),
                                    items: AddListingPropertyDetailsController
                                        .rentPeriods
                                        .map((p) => DropdownMenuItem(
                                            value: p, child: Text(p)))
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        controller.rentPeriod.value = v;
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        addListingLabeledField(
                          label: 'Security Deposit',
                          optionalTag: '(Optional)',
                          child: TextField(
                            controller: controller.depositController,
                            style: GoogleFonts.poppins(
                              color: AppColor.blackColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            keyboardType: TextInputType.number,
                            decoration: addListingInputDecoration(
                              hint: '85',
                              suffix: Padding(
                                padding: const EdgeInsets.only(top: 15),
                                child: Text(
                                  'XAF ',
                                  style: addListingFieldStyle().copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.blackColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        addListingLabeledField(
                          label: 'Available From',
                          child: Obx(
                            () => InkWell(
                              onTap: () =>
                                  controller.pickAvailableDate(context),
                              child: InputDecorator(
                                decoration: addListingInputDecoration(),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      ProjectImages.shortDay,
                                      color: Color(0xff808080),
                                      height: 16,
                                      width: 16,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      controller.formattedAvailableDate,
                                      style: GoogleFonts.poppins(
                                        color: AppColor.blackColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 20),
                  Text('Amenities', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 4),
                  Text(
                    'Provide the details and amenities of your property',
                    style: addListingSubheadingStyle(),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => _amenitiesGrid(controller)),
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

  Widget _saleDetailsSection(AddListingPropertyDetailsController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addListingLabeledField(
          label: 'Sale Price',
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: c.salePriceController,
                  style: GoogleFonts.poppins(
                    color: AppColor.blackColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: addListingInputDecoration(hint: '250000'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Obx(
                  () => DropdownButtonFormField<String>(
                    value: c.currency.value,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down,
                        color: Color(0xff808080)),
                    style: GoogleFonts.poppins(
                      color: AppColor.blackColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: addListingInputDecoration(),
                    items: AddListingPropertyDetailsController.currencies
                        .map((cur) =>
                            DropdownMenuItem(value: cur, child: Text(cur)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) c.currency.value = v;
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        addListingLabeledField(
          label: 'Land Use Type',
          optionalTag: '(Optional)',
          child: Obx(
            () => DropdownButtonFormField<String>(
              value: c.landUseType.value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down,
                  color: Color(0xff808080)),
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              decoration: addListingInputDecoration(),
              items: AddListingPropertyDetailsController.landUseTypes
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e.isEmpty
                          ? 'Select Land Use'
                          : e.replaceAll('_', ' ').toUpperCase()),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) c.landUseType.value = v;
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        addListingLabeledField(
          label: 'Road Access',
          optionalTag: '(Optional)',
          child: Obx(
            () => DropdownButtonFormField<String>(
              value: c.roadAccess.value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down,
                  color: Color(0xff808080)),
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              decoration: addListingInputDecoration(),
              items: AddListingPropertyDetailsController.roadAccessOptions
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e.isEmpty
                          ? 'Select Road Access'
                          : e.toUpperCase()),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) c.roadAccess.value = v;
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Utilities Available', style: addListingSectionTitleStyle()),
        const SizedBox(height: 8),
        Obx(
          () => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AddListingPropertyDetailsController.utilityOptions
                .map(
                  (u) => _chip(
                    u,
                    c.selectedUtilities.contains(u),
                    () => c.toggleUtility(u),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        addListingLabeledField(
          label: 'Title / Survey Info',
          optionalTag: '(Optional)',
          child: TextField(
            controller: c.titleSurveyController,
            style: GoogleFonts.poppins(
              color: AppColor.blackColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            decoration: addListingInputDecoration(
              hint: 'e.g. Freehold Deed #4412, Survey Plan attached',
            ),
          ),
        ),
        const SizedBox(height: 16),
        addListingLabeledField(
          label: 'Video Tour URL',
          optionalTag: '(Optional)',
          child: TextField(
            controller: c.videoUrlController,
            style: GoogleFonts.poppins(
              color: AppColor.blackColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            keyboardType: TextInputType.url,
            decoration: addListingInputDecoration(
              hint: 'https://youtube.com/...',
            ),
          ),
        ),
      ],
    );
  }

  Widget _layoutRow(AddListingPropertyDetailsController c) {
    return Row(
      children: PropertyLayoutOption.values.map((option) {
        final selected = c.layout.value == option;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: option != PropertyLayoutOption.rk1 ? 8 : 0,
            ),
            child: GestureDetector(
              onTap: () => c.selectLayout(option),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 85,
                    width: 80,
                    // padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: AppColor.whiteColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black54.withOpacity(0.2),
                          blurRadius: 3,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: Border.all(
                        color: selected ? AppColor.primaryColor : AppColor.whiteColor,
                        width:  1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          c.layoutLabel(option)=='2 BHK'?
                          SvgPicture.asset(
                            ProjectImages.apartment,
                            width: 22,
                            height: 22,
                            colorFilter: ColorFilter.mode(
                              selected ? AppColor.primaryColor : AppColor.textColor,
                              BlendMode.srcIn,
                            ),
                          )   :
                          c.layoutLabel(option)=='3 BHK'?
                          SvgPicture.asset(
                            ProjectImages.bHk3,
                            width: 22,
                            height: 22,
                            colorFilter: ColorFilter.mode(
                              selected ? AppColor.primaryColor : AppColor.textColor,
                              BlendMode.srcIn,
                            ),
                          ):
                          c.layoutLabel(option)=='Studio'?
                          SvgPicture.asset(
                            ProjectImages.studio,
                            width: 22,
                            height: 22,
                            colorFilter: ColorFilter.mode(
                              selected ? AppColor.primaryColor : AppColor.textColor,
                              BlendMode.srcIn,
                            ),
                          ):SvgPicture.asset(
                            ProjectImages.rk,
                            width: 22,
                            height: 22,
                            colorFilter: ColorFilter.mode(
                              selected ? AppColor.primaryColor : AppColor.textColor,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.layoutLabel(option),
                            style: addListingSectionTitleStyle().copyWith(fontSize: 11,color:  selected ? AppColor.primaryColor : AppColor.textColor,),
                          ),
                          Text(
                            c.layoutSubtitle(option),
                            // textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: addListingSubheadingStyle().copyWith(fontSize: 8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: _checkBadge(),
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _furnishingRow(AddListingPropertyDetailsController c) {
    final items = [
      (FurnishingOption.furnished, 'furnished', ProjectImages.rent),
      (FurnishingOption.semiFurnished, 'semi-furnished', ProjectImages.semiFurnished),
      (FurnishingOption.unfurnished, 'unfurnished', ProjectImages.unFurnished),
    ];
    return Row(
      children: items.map((item) {
        final selected = c.furnishing.value == item.$1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: item.$1 != FurnishingOption.unfurnished ? 8 : 0),
            child: GestureDetector(
              onTap: () => c.selectFurnishing(item.$1),
              child: Container(
                height: 40,
                // padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: AppColor.whiteColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54.withOpacity(0.2),
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: selected ? AppColor.primaryColor : AppColor.whiteColor,
                    width:  1,
                    // width: selected ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        item.$3,
                        width: 16,
                        height: 16,
                        colorFilter: ColorFilter.mode(
                          selected ? AppColor.primaryColor : AppColor.textColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.$2,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            height: 1.4,
                            color: selected
                                ? AppColor.primaryColor
                                : AppColor.textColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                      // Text(
                      //   item.$2,
                      //   textAlign: TextAlign.center,
                      //   // maxLines: 2,
                      //   style: GoogleFonts.poppins(
                      //     height: 1.4,
                      //     color:    selected ? AppColor.primaryColor : AppColor.textColor,
                      //     fontSize: 12,
                      //     fontWeight: FontWeight.w500,
                      //     // height: 1.4,
                      //   )
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _amenitiesGrid(AddListingPropertyDetailsController c) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.5
        // childAspectRatio: 0.90,
        // childAspectRatio: 0.95,
      ),
      itemCount: c.amenities.length,
      itemBuilder: (_, index) {
        final item = c.amenities[index];
        return GestureDetector(
          onTap: () => c.toggleAmenity(item.id),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                // padding: EdgeInsets.symmetric(vertical: 8),
                width: 80,height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: AppColor.whiteColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54.withOpacity(0.2),
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: item.selected ? AppColor.primaryColor : AppColor.whiteColor,
                    width:  1,
                    // width: item.selected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // SvgPicture.asset(
                    //   item.iconPath,
                    //   width: 22,
                    //   height: 22,
                    //   color:  item.selected ? AppColor.primaryColor : AppColor.textColor,
                    //   // colorFilter: ColorFilter.mode(
                    //   //   item.selected ? AppColor.primaryColor : AppColor.textColor,
                    //   //   BlendMode.srcIn,
                    //   // ),
                    // ),
                    item.iconUrl != null && item.iconUrl!.isNotEmpty
                        ? SvgPicture.network(
                      item.iconUrl!,
                      width: 22, height: 22,
                      colorFilter: ColorFilter.mode(
                        item.selected ? AppColor.primaryColor : AppColor.textColor,
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (context, error, stackTrace) {
                        return  SizedBox(
                          width: 22,
                          height: 22,
                          child: Icon(
                            Icons.image_not_supported,
                            size: 18,
                            color: AppColor.textColor,
                          ),
                        );
                      },
                      placeholderBuilder: (_) =>  SizedBox(
                        width: 22,
                        height: 22,
                        child: Icon(
                          Icons.image_not_supported,
                          size: 18,
                          color: AppColor.textColor,
                        ),
                      ),
                    )
                        : SvgPicture.asset(        // Fallback agar URL nahi hai
                      item.iconPath,
                      width: 22, height: 22,
                      colorFilter: ColorFilter.mode(
                        item.selected ? AppColor.primaryColor : AppColor.textColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: addListingSubheadingStyle().copyWith(
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                        color:  item.selected ? AppColor.primaryColor : AppColor.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (item.selected)
                Positioned(top: 4, right: 25, child: _checkBadge()),
            ],
          ),
        );
      },
    );
  }

  Widget _checkBadge() {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: AppColor.primaryColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: const Icon(Icons.check, color: Colors.white, size: 11),
    );
  }
}
