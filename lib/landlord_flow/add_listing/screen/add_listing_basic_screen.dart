import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_basic_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_app_bar.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_form_styles.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

class AddListingBasicScreen extends StatefulWidget {
  AddListingBasicScreen({super.key});

  @override
  State<AddListingBasicScreen> createState() => _AddListingBasicScreenState();
}

class _AddListingBasicScreenState extends State<AddListingBasicScreen> {
  late final AddListingBasicController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AddListingBasicController>()
        ? Get.find<AddListingBasicController>()
        : Get.put(AddListingBasicController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: addListingAppBar(
          controller.isEditMode.value ? "Edit Listing" : 'Add New Listing'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Basic Information', style: addListingHeadingStyle()),
                  const SizedBox(height: 6),
                  Text(
                    "Let's start with some basic details about your property.",
                    style: addListingSubheadingStyle(),
                  ),
                  const SizedBox(height: 20),
                  Text('Listing Purpose', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 12),
                  Obx(() => _purposeRow(controller)),
                  Obx(() {
                    if (!controller.isSale) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Text('Your Role', style: addListingSectionTitleStyle()),
                        const SizedBox(height: 12),
                        _sellerTypeRow(controller),
                      ],
                    );
                  }),
                  const SizedBox(height: 24),
                  Text('Property Type', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 12),
                  Obx(() => _propertyTypeRow(controller)),
                  const SizedBox(height: 24),
                  Text('Listing Type', style: addListingSectionTitleStyle()),
                  const SizedBox(height: 12),
                  Obx(() => _listingTypeRow(controller)),
                  Obx(() {
                    if (controller.isSale) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          'Stay Type',
                          style: addListingSectionTitleStyle(),
                        ),
                        const SizedBox(height: 12),
                        _stayTypeRow(controller),
                      ],
                    );
                  }),
                  // _listingTypeRow(controller),
                  // Text('Listing Type', style: addListingSectionTitleStyle()),
                  // const SizedBox(height: 12),
                  // _listingTypeRow(controller),
                  const SizedBox(height: 24),
                  addListingLabeledField(
                    label: 'Property Title',
                    child: TextFormField(
                      controller: controller.propertyTitleController,
                      style: GoogleFonts.poppins(
                        color: Color(0xff808080),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: addListingInputDecoration(
                        hint: controller.isSale
                            ? 'e.g. Modern 3-Bedroom Villa with Garden'
                            : 'Enter property title',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  addListingLabeledField(
                    label: 'About you',
                    // optionalTag: '(Optional)',
                    child: Stack(
                      children: [
                        TextField(
                          controller: controller.aboutController,
                          style: addListingFieldStyle(),
                          maxLines: 5,
                          maxLength: AddListingBasicController.aboutMaxLength,
                          maxLengthEnforcement: MaxLengthEnforcement.enforced,
                          buildCounter:
                              (
                                _, {
                                required currentLength,
                                required isFocused,
                                maxLength,
                              }) => null,
                          decoration: addListingInputDecoration(
                            hint:
                                'Tell us a little about yourself or your property business...',
                          ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Obx(
                            () => Text(
                              '${controller.aboutCharCount.value}/${AddListingBasicController.aboutMaxLength}',
                              style: addListingSubheadingStyle(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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

  // Widget _propertyTypeRow(AddListingBasicController c) {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: _typeCard(
  //           label: 'Apartment',
  //           icon: ProjectImages.apartment,
  //           selected: c.propertyType.value == PropertyTypeOption.apartment,
  //           onTap: () => c.selectPropertyType(PropertyTypeOption.apartment),
  //         ),
  //       ),
  //       const SizedBox(width: 8),
  //       Expanded(
  //         child: _typeCard(
  //           label: 'House',
  //           icon: ProjectImages.house,
  //           selected: c.propertyType.value == PropertyTypeOption.house,
  //           onTap: () => c.selectPropertyType(PropertyTypeOption.house),
  //         ),
  //       ),
  //       const SizedBox(width: 8),
  //       Expanded(
  //         child: _typeCard(
  //           label: 'Room',
  //           icon: ProjectImages.room,
  //           selected: c.propertyType.value == PropertyTypeOption.room,
  //           onTap: () => c.selectPropertyType(PropertyTypeOption.room),
  //         ),
  //       ),
  //       const SizedBox(width: 8),
  //       Expanded(
  //         child: _typeCard(
  //           label: "PG's & Beds",
  //           icon:ProjectImages.pgBeds,
  //           selected: c.propertyType.value == PropertyTypeOption.pgBeds,
  //           onTap: () => c.selectPropertyType(PropertyTypeOption.pgBeds),
  //         ),
  //       ),
  //     ],
  //   );
  // }
  Widget _purposeRow(AddListingBasicController c) {
    final options = [
      ('rent', 'For Rent', Icons.vpn_key_outlined),
      ('sale', 'For Sale', Icons.sell_outlined),
    ];
    return Row(
      children: options.map((opt) {
        final selected = c.purpose.value == opt.$1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: opt.$1 == 'rent' ? 10 : 0),
            child: GestureDetector(
              onTap: () => c.selectPurpose(opt.$1),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColor.primaryColor.withOpacity(0.06)
                      : AppColor.whiteColor,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: selected ? AppColor.primaryColor : AppColor.whiteColor,
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54.withOpacity(0.15),
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      opt.$3,
                      size: 18,
                      color: selected ? AppColor.primaryColor : AppColor.blackColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      opt.$2,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColor.primaryColor
                            : AppColor.blackColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sellerTypeRow(AddListingBasicController c) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AddListingBasicController.sellerTypeOptions.map((item) {
        final val = item['value']!;
        final label = item['label']!;
        final selected = c.sellerType.value == val;
        return GestureDetector(
          onTap: () => c.selectSellerType(val),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? AppColor.primaryColor.withOpacity(0.08)
                  : AppColor.whiteColor,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: selected ? AppColor.primaryColor : AppColor.whiteColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54.withOpacity(0.15),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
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
      }).toList(),
    );
  }

  Widget _propertyTypeRow(AddListingBasicController c) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: c.propertyTypes.map((item) {
        return SizedBox(
          width: 80,
          child: _typeCard(
            label: item.name ?? '',
            icon: item.icon ?? '',
            selected: c.selectedPropertyTypeId.value == item.id,
            onTap: () => c.selectPropertyType(item.id ?? 0,item.name),
          ),
        );
      }).toList(),
    );
  }

  Widget _listingTypeRow(AddListingBasicController c) {
    final items = c.listingTypes;

    return SizedBox(
      height: 55,
      // height: 65,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        clipBehavior: Clip.none,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final item = items[index];

          return Obx(() {
            final isSelected = c.selectedListingTypeId.value == item.id;

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 4,
              ),
              child: SizedBox(
                width: 170,
                child: GestureDetector(
                  onTap: () => c.selectListingType(item.id ?? 0,item.name),
                  child: Container(
                    height: 55,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    // decoration: BoxDecoration(
                    //   color: AppColor.whiteColor,
                    //   borderRadius: BorderRadius.circular(3),
                    //   boxShadow: [
                    //     BoxShadow(
                    //       color: Colors.black54.withOpacity(0.2),
                    //       blurRadius: 3,
                    //       offset: const Offset(0, 2),
                    //     ),
                    //   ],
                    //   border: Border.all(
                    //     color: isSelected
                    //         ? AppColor.primaryColor
                    //         : AppColor.whiteColor,
                    //     width: 1,
                    //   ),
                    // ),
                    decoration: BoxDecoration(
                      color: AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: isSelected ? AppColor.primaryColor : AppColor.whiteColor,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black54.withOpacity(0.2),
                          blurRadius: 3,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.network(
                          item.icon.toString(),
                          width: 16,
                          height: 16,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.error, size: 25),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          item.name.toString(),
                          style: GoogleFonts.poppins(
                            color: isSelected
                                ? AppColor.primaryColor
                                : AppColor.blackColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _stayTypeRow(AddListingBasicController c) {
    return SizedBox(
      height: 55,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: c.stayTypes.length,
        itemBuilder: (context, index) {
          final item = c.stayTypes[index];

          return Obx(() {
            final isSelected = c.selectedStayType.value == item;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: SizedBox(
                width: 170,
                child: GestureDetector(
                  onTap: () => c.selectStayType(item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: isSelected
                            ? AppColor.primaryColor
                            : Colors.white,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black54.withOpacity(.2),
                          blurRadius: 3,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item == 'Long Stay'
                              ? Icons.hotel
                              : Icons.schedule,
                          size: 18,
                          color: isSelected
                              ? AppColor.primaryColor
                              : AppColor.blackColor,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          item,
                          style: GoogleFonts.poppins(
                            color: isSelected
                                ? AppColor.primaryColor
                                : AppColor.blackColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  // Widget _listingTypeRow(AddListingBasicController c) {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: _listingCard(
  //           label: 'Rent',
  //           icon: ProjectImages.rent,
  //           selected: c.listingType.value == ListingTypeOption.rent,
  //           onTap: () => c.selectListingType(ListingTypeOption.rent),
  //           tall: true,
  //         ),
  //       ),
  //       const SizedBox(width: 12),
  //       Expanded(
  //         child: _listingCard(
  //           label: 'Short Stay',
  //           icon: ProjectImages.shortDay,
  //           selected: c.listingType.value == ListingTypeOption.shortStay,
  //           onTap: () => c.selectListingType(ListingTypeOption.shortStay),
  //           tall: true,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _typeCard({
    required String label,
    required String icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 65,
            width: 80,
            // padding: const EdgeInsets.all(8),
            // padding: EdgeInsets.symmetric(horizontal: 5,vertical: 5),
            decoration: BoxDecoration(
              color: AppColor.whiteColor,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: selected ? AppColor.primaryColor : AppColor.whiteColor,
                width: 1,
                // width: selected ? 1 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black54.withOpacity(0.2),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.network(
                  icon,
                  width: 15,
                  height: 15,
                  color: selected ? AppColor.primaryColor : AppColor.textColor,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.error, size: 25);
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: addListingSubheadingStyle().copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? AppColor.primaryColor
                        : AppColor.textColor,
                  ),
                ),
              ],
            ),
          ),
          if (selected)
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: AppColor.primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 11),
              ),
            ),
        ],
      ),
    );
  }

  Widget _listingCard({
    required String label,
    required String icon,
    required bool selected,
    required VoidCallback onTap,
    bool tall = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55,
        // height: tall ? 72 : 64,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(3),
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
            // width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon(
            //   icon,
            //   color: selected ? AppColor.primaryColor : AppColor.textColor,
            //   size: 28,
            // ),
            Image.network(
              icon,
              width: 16,
              height: 16,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.error, size: 25);
              },
              /*color: selected ? AppColor.primaryColor : AppColor.blackColor,*/
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  color: selected ? AppColor.primaryColor : AppColor.blackColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
