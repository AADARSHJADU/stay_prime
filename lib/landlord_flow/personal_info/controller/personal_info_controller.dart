import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart' as http_parser;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/personal_info/model/business_type_model.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../auth/model/login_model.dart';
import '../../../utils/app_constant.dart';
import '../../dashboard/screen/main_shell_screen.dart';

enum VerificationDocument { governmentId, proofOfAddress }

class PersonalInfoController extends GetxController with WidgetsBindingObserver {
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final aboutController = TextEditingController();
  final businessNameController = TextEditingController();

  /// 0 = Personal Info, 1 = Business Info, 2 = Verification
  final RxInt currentStepIndex = 0.obs;

  final Rx<String?> profileImagePath = Rx<String?>(null);
  final Rx<String?> governmentIdPath = Rx<String?>(null);
  final Rx<String?> proofOfAddressPath = Rx<String?>(null);

  // final RxnString selectedBusinessType = RxnString();
  final RxnString selectedYearsExperience = RxnString();
  final RxnString selectedPropertyCount = RxnString();

  final RxBool isLoading = false.obs;
  final RxBool isVerificationSubmitted = false.obs;
  final Rx<DateTime?> verificationSubmittedAt = Rx<DateTime?>(null);
  final RxList<BusinessTypesDataModel> businessTypes =
      <BusinessTypesDataModel>[].obs;

  final RxnString selectedBusinessType = RxnString(); // Name
  final RxnInt selectedBusinessTypeId = RxnInt(); // ID

  static const int aboutMaxLength = 200;
  final ImagePicker picker = ImagePicker();

  static const List<String> stepLabels = [
    'Personal Info',
    'Business Info',
    'Verification',
  ];

  // static const List<String> businessTypes = [
  //   'Individual Landlord',
  //   'Property Management Company',
  //   'Real Estate Agency',
  //   'Developer / Builder',
  //   'Other',
  // ];

  static const List<String> yearsInBusiness = [
    'Less than 1 year',
    '1–2 years',
    '3–5 years',
    '6–10 years',
    '10+ years',
  ];

  static const List<String> propertyCounts = [
    '1',
    '2–5',
    '6–10',
    '11–20',
    '20+',
  ];

  bool get bothDocumentsUploaded =>
      governmentIdPath.value != null && proofOfAddressPath.value != null;

  String get formattedSubmittedDate {
    final date = verificationSubmittedAt.value ?? DateTime.now();
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return 'Submitted on ${months[date.month - 1]} ${date.day}, ${date.year}';
  }


  // ===== STRIPE CONNECT =====
  final RxBool isStripeLoading = false.obs;
  final RxBool stripeDetailsSubmitted = false.obs;
  final RxString isStripeConnected = "false".obs;
  final RxBool stripePayoutsEnabled = false.obs;
  final RxBool stripeOnboardingInProgress = false.obs;

  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSub;

  bool get isStripeVerified =>
      stripeDetailsSubmitted.value && stripePayoutsEnabled.value;



  void onBack() {
    if (currentStepIndex.value == 2 && isVerificationSubmitted.value) {
      Get.back();
      return;
    }
    if (currentStepIndex.value > 0) {
      currentStepIndex.value--;
    } else {
      Get.back();
    }
  }

  Future<void> pickProfilePhoto() async {
    await _pickImage((path) => profileImagePath.value = path);
  }

  Future<void> pickDocument(VerificationDocument document) async {
    if (isVerificationSubmitted.value) return;

    await _pickImage((path) {
      switch (document) {
        case VerificationDocument.governmentId:
          governmentIdPath.value = path;
          break;
        case VerificationDocument.proofOfAddress:
          proofOfAddressPath.value = path;
          break;
      }
    });
  }

  Future<void> _pickImage(void Function(String path) onPicked) async {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () async {
                Get.back();
                final XFile? image = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70,
                );
                if (image != null) {
                  onPicked(image.path);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Gallery'),
              onTap: () async {
                Get.back();
                final XFile? image = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 70,
                );
                if (image != null) {
                  onPicked(image.path);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> onContinue() async {
    if (currentStepIndex.value == 0) {
      await _submitPersonalInfo();
    } else if (currentStepIndex.value == 1) {
      await _submitBusinessInfo();
    }
  }

  Future<void> submitVerification() async {
    if (!bothDocumentsUploaded) {
      _error('Please upload both required documents');
      return;
    }
    if (!isStripeVerified) {
      _error('Please complete your Stripe account setup first');
      return;
    }

    isLoading.value = true;
    await landlordOnboardingApi();
  }

  void goToDashboard() {
    Get.offAll(() => MainShellScreen());
  }

  void contactSupport() {
    Get.snackbar(
      'Support',
      'Contact support — wire your help flow here.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> _submitPersonalInfo() async {
    final name = fullNameController.text.trim();
    final phone = phoneController.text.trim();
    final city = cityController.text.trim();

    if (name.isEmpty) {
      _error('Please enter your full name');
      return;
    }
    if (phone.isEmpty) {
      _error('Please enter your phone number');
      return;
    }
    if (phone.length < 10) {
      _error('Please enter a valid phone number');
      return;
    }
    if (city.isEmpty) {
      _error('Please enter your city');
      return;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 400));
    isLoading.value = false;
    currentStepIndex.value = 1;
  }

  Future<void> _submitBusinessInfo() async {
    final businessName = businessNameController.text.trim();
    print("selectedYearsExperience==${selectedYearsExperience.value}");
    print("selectedBusinessType==${selectedBusinessType.value}");
    print("businessName==${businessName}");

    if (businessName.isEmpty) {
      _error('Please enter your business or display name');
      return;
    }
    if (selectedBusinessType.value == null || selectedBusinessType.value!.isEmpty) {
      _error('Please select business type');
      return;
    }
    if (selectedYearsExperience.value == null || selectedYearsExperience.value!.isEmpty) {
      _error('Please select years of experience');
      return;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 400));
    isLoading.value = false;
    currentStepIndex.value = 2;
  }

  void _error(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    landlordBusinessType();
    _initStripeDeepLinks();
    checkStripeStatus(showSuccessSnackbar: false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onAppResumedCheckStripe();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    fullNameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    aboutController.dispose();
    businessNameController.dispose();
    _linkSub?.cancel();
    super.onClose();
  }

  Future<void> landlordBusinessType() async {
    try {
      isLoading.value = true;

      SharedPreferences prefs =
      await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";

      String? userString = prefs.getString("user");

      if (userString != null) {
        Map<String, dynamic> userMap = jsonDecode(userString);

        User user = User.fromJson(userMap);
        fullNameController.text = user.name.toString();
        phoneController.text = user.mobile.toString();
        debugPrint(user.name);
        debugPrint(user.mobile);
      }
      String url =
          AppConstant.baseUrl + AppConstant.landlordBusinessType;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      debugPrint(url);
      debugPrint("statusCode===${response.statusCode.toString()}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        BusinessTypesModel model =
        BusinessTypesModel.fromJson(jsonData);

        businessTypes.assignAll(model.data ?? []);
      }
    } catch (e) {
      debugPrint("landlordBusinessType Error => $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<http.MultipartFile> createImageMultipartFile(
      String fieldName,
      String imagePath,
      ) async {
    File imageFile = File(imagePath);

    String fileExtension =
    imagePath.split('.').last.toLowerCase();

    String mimeType = 'image/jpeg';

    if (fileExtension == 'png') {
      mimeType = 'image/png';
    } else if (fileExtension == 'jpg' ||
        fileExtension == 'jpeg') {
      mimeType = 'image/jpeg';
    } else if (fileExtension == 'webp') {
      mimeType = 'image/webp';
    } else if (fileExtension == 'svg') {
      mimeType = 'image/svg+xml';
    }

    debugPrint("Field: $fieldName");
    debugPrint("Path: $imagePath");
    debugPrint("Extension: $fileExtension");
    debugPrint("MimeType: $mimeType");

    var stream = http.ByteStream(imageFile.openRead());
    var length = await imageFile.length();

    return http.MultipartFile(
      fieldName,
      stream,
      length,
      filename: "${fieldName}.$fileExtension",
      contentType: http_parser.MediaType.parse(mimeType),
    );
  }

  Future<void> landlordOnboardingApi() async {
    try {
      isLoading.value = true;

      SharedPreferences prefs =
      await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";

      String url =
          AppConstant.baseUrl + AppConstant.landlordOnboarding;

      var request = http.MultipartRequest(
        "POST",
        Uri.parse(url),
      );

      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      /// Text Fields
      request.fields["fullName"] =
          fullNameController.text.trim();
      request.fields["phoneNumber"] =
          phoneController.text.trim();

      request.fields["city"] =
          cityController.text.trim();

      request.fields["aboutYou"] =
          aboutController.text.trim();

      request.fields["businessName"] =
          businessNameController.text.trim();

      request.fields["businessTypeId"] =
          selectedBusinessTypeId.value?.toString() ?? "";

      // request.fields["businessTypeId"] =
      //     selectedBusinessType.value ?? "";

      request.fields["yearsInBusiness"] =
          selectedYearsExperience.value ?? "";

      request.fields["numberOfProperties"] =
          selectedPropertyCount.value ?? "";

      /// Profile Image
      if (profileImagePath.value != null) {
        request.files.add(
          await createImageMultipartFile(
            "profile_pic",
            profileImagePath.value!,
          ),
        );
      }

      /// Government ID
      if (governmentIdPath.value != null) {
        request.files.add(
          await createImageMultipartFile(
            "governmentId",
            governmentIdPath.value!,
          ),
        );
      }

      /// Proof Of Address
      if (proofOfAddressPath.value != null) {
        request.files.add(
          await createImageMultipartFile(
            "proofOfAddress",
            proofOfAddressPath.value!,
          ),
        );
      }

      debugPrint("URL => $url");
      debugPrint("token => $token");
      debugPrint("Fields => ${request.fields}");

      final streamedResponse = await request.send();

      final response =
      await http.Response.fromStream(streamedResponse);

      debugPrint("Status => ${response.statusCode}");
      debugPrint("Response => ${response.body}");
      for (var file in request.files) {
        debugPrint(
          "UPLOAD => ${file.field} | ${file.filename}",
        );
      }

      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        verificationSubmittedAt.value = DateTime.now();
        isVerificationSubmitted.value = true;

        Get.snackbar(
          "Success",
          "Verification submitted successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        final json =
        jsonDecode(response.body);

        Get.snackbar(
          "Error",
          json["message"] ?? "Something went wrong",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("landlordOnboardingApi Error => $e");

      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }


  // ===== STRIPE CONNECT METHODS =====

  Future<void> _initStripeDeepLinks() async {
    try {
      _appLinks = AppLinks();
      _linkSub = _appLinks.uriLinkStream.listen((uri) {
        debugPrint("Stripe deep link => $uri");
        if (uri.host == 'stripe') {
          checkStripeStatus();
        }
      });
    } catch (e) {
      debugPrint("Stripe deep link init error => $e");
    }
  }

  /// Jab landlord app par wapas aaye (background se), fallback check
  Future<void> onAppResumedCheckStripe() async {
    if (stripeOnboardingInProgress.value) {
      await checkStripeStatus();
    }
  }

  Future<void> startStripeOnboarding() async {
    try {
      isStripeLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";

      String url = AppConstant.baseUrl + AppConstant.stripeOnboard;

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("stripeOnboard url => $url");
      debugPrint("stripeOnboard status => ${response.statusCode}");
      debugPrint("stripeOnboard body => ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final stripeUrl = json['url'] ?? json['data']?['url'];

        if (stripeUrl == null) {
          _error("Stripe onboarding URL not found");
          return;
        }

        stripeOnboardingInProgress.value = true;

        final launched = await launchUrl(
          Uri.parse(stripeUrl),
          mode: LaunchMode.externalApplication,
        );

        if (!launched) {
          _error("Could not open Stripe onboarding page");
        }
      } else {
        final json = jsonDecode(response.body);
        _error(json["message"] ?? "Something went wrong");
      }
    } catch (e) {
      debugPrint("startStripeOnboarding Error => $e");
      _error(e.toString());
    } finally {
      isStripeLoading.value = false;
    }
  }

  void applyStripeStatusPayload(
    Map<String, dynamic> json, {
    bool showFeedback = false,
    bool showSuccessSnackbar = true,
  }) {
    final dynamic rawData = json['data'] ?? json;
    final Map<String, dynamic> data =
        rawData is Map<String, dynamic> ? rawData : <String, dynamic>{};

    final bool detailsSubmitted =
        (data['details_submitted'] ?? data['detailsSubmitted']) == true;
    final bool payoutsEnabled =
        (data['payouts_enabled'] ?? data['payoutsEnabled']) == true;

    stripeDetailsSubmitted.value = detailsSubmitted;
    stripePayoutsEnabled.value = payoutsEnabled;

    final bool wasConnected = isStripeConnected.value == 'success';
    final bool verified = detailsSubmitted && payoutsEnabled;
    isStripeConnected.value = verified ? 'success' : 'false';

    if (verified) {
      stripeOnboardingInProgress.value = false;
      if (showSuccessSnackbar && (!wasConnected || showFeedback)) {
        Get.snackbar(
          "Success",
          "Your Stripe account is verified. You're ready to receive payments!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } else if (showFeedback) {
      stripeOnboardingInProgress.value = false;
      _error(
        'Stripe account setup is incomplete. Please complete your Stripe onboarding first.',
      );
    }
  }

  Future<void> checkStripeStatus({
    bool showFeedback = false,
    bool showSuccessSnackbar = true,
  }) async {
    try {
      isStripeLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";
      if (token.isEmpty) {
        stripeDetailsSubmitted.value = false;
        stripePayoutsEnabled.value = false;
        isStripeConnected.value = 'false';
        return;
      }

      String url = AppConstant.baseUrl + AppConstant.stripeStatus;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("stripeStatus url => $url");
      debugPrint("stripeStatus status => ${response.statusCode}");
      debugPrint("stripeStatus body => ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) {
          applyStripeStatusPayload(
            json,
            showFeedback: showFeedback,
            showSuccessSnackbar: showSuccessSnackbar,
          );
        }
      } else {
        stripeDetailsSubmitted.value = false;
        stripePayoutsEnabled.value = false;
        isStripeConnected.value = 'false';
        if (showFeedback) {
          stripeOnboardingInProgress.value = false;
          _error('Unable to verify Stripe account status. Please try again.');
        }
      }
    } catch (e) {
      debugPrint("checkStripeStatus Error => $e");
      if (showFeedback) {
        stripeOnboardingInProgress.value = false;
        _error('Unable to check Stripe status. Please try again.');
      }
    } finally {
      isStripeLoading.value = false;
    }
  }



  // Future<void> landlordOnboardingApi(String email, String password) async {
  //   try {
  //     String url = AppConstant.baseUrl + AppConstant.landlordOnboarding;
  //
  //     final response = await http.post(
  //       Uri.parse(url),
  //       headers: {
  //         "Accept": "application/json",
  //         "Content-Type": "application/json",
  //       },
  //       body: jsonEncode({
  //         "profile_pic": email,
  //         "phoneNumber": password,
  //         "city": password,
  //         "aboutYou": password,
  //         "businessName": password,
  //         "businessTypeId": password,
  //         "yearsInBusiness": password,
  //         "numberOfProperties": password,
  //         "governmentId": password,
  //         "proofOfAddress": password,
  //       }),
  //     );
  //
  //     debugPrint("landlordOnboardingApi URL: $url");
  //     debugPrint("landlordOnboardingApi Response: ${response.body}");
  //
  //     if (response.statusCode == 200) {
  //       // LoginModel loginModel =
  //       // LoginModel.fromJson(jsonDecode(response.body));
  //       //
  //       // SharedPreferences prefs =
  //       // await SharedPreferences.getInstance();
  //       //
  //       // // Save Token
  //       // await prefs.setString("token", loginModel.data?.token ?? "");
  //       //
  //       // // Save User Data
  //       // await prefs.setString("user", jsonEncode(loginModel.data?.user?.toJson()));
  //       //
  //       // // Save Login Status
  //       // await prefs.setBool("isLoggedIn", true);
  //       //
  //       // // Get role from API response
  //       // String? userRole = loginModel.data?.user?.role;
  //       // bool? isFirstLogin = loginModel.data?.user?.isFirstTime;
  //       //
  //       // debugPrint("isFirstLogin => $isFirstLogin");
  //       // debugPrint("Token => ${loginModel.data?.token}");
  //       // debugPrint("User Name => ${loginModel.data?.user?.name}");
  //       // debugPrint("User Role from API => $userRole");
  //       // String? whichLogin = prefs.getString('whichLogin');
  //       // Navigate based on API response role, not SharedPreferences
  //
  //       // if (whichLogin == '1') {
  //       //   // if (userRole == 'tenant') {
  //       //   debugPrint('Navigating to Tenant Flow');
  //       //
  //       //   // Set tenant session
  //       //   final session = TenantSessionService.to;
  //       //   await session.setLoggedIn(true);
  //       //
  //       //   // Navigate to tenant dashboard
  //       //   if (session.hasPendingAction) {
  //       //     if (Get.key.currentState?.canPop() ?? false) {
  //       //       Get.back();
  //       //     }
  //       //     await TenantAccessGuard.resumePendingAction();
  //       //   } else if (Get.key.currentState?.canPop() ?? false) {
  //       //     Get.back();
  //       //   } else {
  //       //     Get.offAll(() => TenantBottomNavScreen());
  //       //   }
  //       // } else if (whichLogin != '1') {
  //       //   debugPrint('Navigating to Landlord Flow');
  //       //   if(isFirstLogin!){
  //       //     Get.to(() => PersonalInfoScreen());
  //       //   }else{
  //       //     Get.offAll(() => MainShellScreen());
  //       //   }
  //       // } else {
  //       //   // Default fallback based on whichLogin if role is not recognized
  //       //   String? whichLogin = prefs.getString('whichLogin');
  //       //   debugPrint('Role not recognized, using whichLogin: $whichLogin');
  //       //
  //       //   if (whichLogin == '1') {
  //       //     final session = TenantSessionService.to;
  //       //     await session.setLoggedIn(true);
  //       //     Get.offAll(() => TenantBottomNavScreen());
  //       //   } else {
  //       //     if(isFirstLogin!){
  //       //       Get.to(() => PersonalInfoScreen());
  //       //     }else{
  //       //       Get.offAll(() => MainShellScreen());
  //       //     }
  //       //     // Get.to(() => PersonalInfoScreen());
  //       //     // Get.offAll(() => MainShellScreen());
  //       //   }
  //       // }
  //
  //       Get.snackbar(
  //         'Success',
  //         'Login successful!',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.green,
  //         colorText: Colors.white,
  //       );
  //
  //     } else {
  //       final responseData = jsonDecode(response.body);
  //
  //       Get.snackbar(
  //         'Error',
  //         responseData['message'] ?? 'Login Failed',
  //         snackPosition: SnackPosition.BOTTOM,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint("Error landlordOnboardingApi: $e");
  //     Get.snackbar(
  //       'Error',
  //       'Something went wrong. Please try again.',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   }
  // }


}
