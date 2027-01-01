import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

class ProfileScreen extends StatefulWidget {
  final bool isViewOnly;
  final bool showBackButton;
  final int? landlordId;
  final String? landlordName;
  final String? landlordPhoto;
  final String? landlordEmail;
  final String? landlordMobile;

  const ProfileScreen({
    super.key,
    this.isViewOnly = false,
    this.showBackButton = false,
    this.landlordId,
    this.landlordName,
    this.landlordPhoto,
    this.landlordEmail,
    this.landlordMobile,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // final ProfileController controller = Get.put(ProfileController());
  late final ProfileController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    // Landlord profile view count API (post-frame, bina shared controller state mutate kiye)
    if (widget.isViewOnly && widget.landlordId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.recordProfileView(widget.landlordId!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primaryColor,
      // backgroundColor: const Color(0xffF3F4F6),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildBlueHeader(controller,context),
            SizedBox(height: 15,),
            Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(30),
                  topLeft: Radius.circular(30)
                )
                // borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(
                  children: [
                    if (!widget.isViewOnly)
                    Obx(() => _verifiedCard(controller.isVerified.value)),
                    if (!widget.isViewOnly) const SizedBox(height: 16),
                  if (!widget.isViewOnly) ...[
                    _menuTile(
                      icon: ProjectImages.personalInfo,
                      label: 'Personal Info',
                      onTap: controller.openPersonalInfo,
                    ),
                    SizedBox(height: 15,),
                    _menuTile(
                      icon: ProjectImages.listingBottom,
                      label: 'Received Bookings',
                      onTap: controller.openReceivedBookings,
                    ),
                    SizedBox(height: 15,),
                    _menuTile(
                      icon: ProjectImages.notificationProfile,
                      label: 'Notification',
                      onTap: controller.openNotifications,
                    ),SizedBox(height: 15,),
                    _menuTile(
                      icon: ProjectImages.legalInfo,
                      label: 'Legal Information',
                      onTap: controller.openLegalInfo,
                    ),SizedBox(height: 15,),
                    _menuTile(
                      icon: ProjectImages.helpSupport,
                      label: 'Help & Support',
                      onTap: controller.openHelpSupport,
                    ),SizedBox(height: 15,),
                    _menuTile(
                      icon: ProjectImages.mySubscriptionProfile,
                      label: 'My Property Boosts',
                      onTap: controller.openSubscription,
                    ),
                    SizedBox(height: 15),
                    _menuTile(
                      icon: ProjectImages.deleteProfile,
                      label: 'Delete Profile',
                      onTap: deleteProfileDailog,
                      // onTap: controller.deleteProfile,
                      // isDestructive: true,
                    ),
                    SizedBox(height: 15,),
                    _menuTile(
                      icon: ProjectImages.logout,
                      label: 'Logout',
                      onTap: controller.logout,
                      isDestructive: true,
                    ),
                    ],
                    // ✅ Landlord profile view — sirf basic info dikhao
                    if (widget.isViewOnly)
                      _landlordInfoCard(),
                    // const Divider(height: 24),
                    // _logoutTile(controller.logout),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // Landlord ki profile pe sirf yeh dikhega
  Widget _landlordInfoCard() {
    final name = (widget.landlordName ?? '').trim();
    final email = (widget.landlordEmail ?? '').trim();
    final mobile = (widget.landlordMobile ?? '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF9FCFA),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About Landlord',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textColor,
                ),
              ),
              if (name.isNotEmpty) ...[
                const SizedBox(height: 12),
                _infoRow(Icons.person_outline, name),
              ],
              if (email.isNotEmpty) ...[
                const SizedBox(height: 8),
                _infoRow(Icons.email_outlined, email),
              ],
              if (mobile.isNotEmpty) ...[
                const SizedBox(height: 8),
                _infoRow(Icons.phone_outlined, mobile),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColor.primaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColor.textColor,
            ),
          ),
        ),
      ],
    );
  }

  void deleteProfileDailog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title:  Text('Delete Profile?',
        style: GoogleFonts.poppins(
          color: AppColor.textColor,
          fontWeight: FontWeight.w500,
          fontSize: 25
        ),
        ),
        content:  Text(
          'Are you sure you want to delete your profile? This action is permanent and cannot be undone.',
          style: GoogleFonts.poppins(
              color: AppColor.textColor,
              fontWeight: FontWeight.w400,
              fontSize: 14
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Get.back();
              controller.deleteProfileApi();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildBlueHeader(ProfileController c, context) {
    Widget buildContent(String picUrl, String nameText, String emailText) {
      return Column(
        children: [
          if (widget.isViewOnly || widget.showBackButton)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back_ios,
                    color: Colors.white, size: 20),
              ),
            ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColor.whiteColor, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: ClipOval(
                    child: picUrl.isNotEmpty
                        ? Image.network(
                            picUrl,
                            height: 80,
                            width: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                ProjectImages.profileImg,
                                height: 80,
                                width: 80,
                                fit: BoxFit.cover,
                              );
                            },
                          )
                        : Image.asset(
                            ProjectImages.profileImg,
                            height: 80,
                            width: 80,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              ),
              if (!widget.isViewOnly)
                Positioned(
                  right: -5,
                  bottom: -5,
                  child: InkWell(
                    onTap: () {
                      _pickImage(context);
                    },
                    child: SvgPicture.asset(
                      ProjectImages.camera,
                      height: 32,
                      width: 32,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            nameText,
            style: GoogleFonts.poppins(
              color: AppColor.whiteColor,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          if (!widget.isViewOnly)
            Text(
              emailText,
              style: GoogleFonts.poppins(
                color: AppColor.whiteColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 40),
      decoration: BoxDecoration(color: AppColor.primaryColor),
      child: widget.isViewOnly
          ? buildContent(
              ListingUtils.resolveImageUrl(widget.landlordPhoto),
              (widget.landlordName ?? '').trim(),
              '',
            )
          : Obx(
              () => buildContent(
                c.profilePicUrl.value,
                c.displayName,
                c.email.value,
              ),
            ),
    );
  }

  Future<void> _pickImage(context) async {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Camera'),
                  onTap: ()  {
                    Navigator.pop(context);
                    controller.pickImageFromCamera();
                  }
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: ()  {
                  Navigator.pop(context);
                  controller.pickImageFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _verifiedCard(String verified) {
    final bool isPending = verified.toLowerCase() == "pending";

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF9FCFA),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            ProjectImages.verifyStatus,
            width: 24,
            height: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verified Status',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isPending
                      ? 'Your verification is under review'
                      : 'Your account is verified',
                  style: GoogleFonts.poppins(
                    color: isPending
                        ? const Color(0xffF59E0B)
                        : const Color(0xff168648),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  isPending
                      ? 'We are reviewing your submitted documents.'
                      : 'Thank you for verifying your identity.',
                  style: GoogleFonts.poppins(
                    color: const Color(0xff8C8C8C),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: isPending
                  ? const Color(0xffFEF3C7)
                  : const Color(0xffEAFEF1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isPending ? "Pending" : "Verified",
              style: GoogleFonts.poppins(
                color: isPending
                    ? const Color(0xffD97706)
                    : const Color(0xff168648),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _verifiedCard(String verified) {
  Widget _menuTile({
    required String icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? const Color(0xffDC2626) : AppColor.textColor;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColor.greyColor.withOpacity(0.2),
              // color: Colors.black54.withOpacity(0.2),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            SvgPicture.asset(icon,width: 20,height: 20,color: AppColor.blackColor,),
            // Icon(icon, size: 22, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            isDestructive ?
            SizedBox():
            Icon(Icons.chevron_right, color:Color(0xff4B4F63), size: 25),
          ],
        ),
      ),
    );
  }

  Widget _logoutTile(VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.logout, size: 22, color: Color(0xffDC2626)),
            const SizedBox(width: 14),
            Text(
              'Logout',
              style: GoogleFonts.poppins(
                color: const Color(0xffDC2626),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
