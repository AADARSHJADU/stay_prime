import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../utils/app_constant.dart';
import '../model/privacy_policy_model.dart';

class PrivacyPolicyController extends GetxController {
  RxBool isLoading = true.obs;
  RxString htmlContent = ''.obs;
  RxString updatedAt = ''.obs;
  RxString whichCall = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    whichCall.value = args['whichCall'];
    // debugPrint('whichCall===${whichCall.value}');

    if(whichCall.value=='policy'){
      getPrivacyPolicy();
    }else{
      getTermsCondition();
    }


  }

  Future<void> getPrivacyPolicy() async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";
      String whichCall = prefs.getString("whichLogin") ?? "";
      String url = "";
      debugPrint("whichLogin===$whichCall");
      if (whichCall == '1') {
        url = AppConstant.baseUrl + AppConstant.tenantPolicy;
      } else {
        url = AppConstant.baseUrl + AppConstant.landlordPolicy;
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint(url);
      debugPrint(response.body);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        PrivacyPolicyModel model = PrivacyPolicyModel.fromJson(jsonData);

        htmlContent.value = model.data?.content ?? "";
        debugPrint("Privacy Policy==${htmlContent.value}");
        updatedAt.value = model.data?.updatedAt ?? "";
      } else {
        debugPrint("Privacy Policy Failed to load privacy policy");
      }
    } catch (e) {
      debugPrint("Privacy Policy Error => $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getTermsCondition() async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";
      String whichCall = prefs.getString("whichLogin") ?? "";
      String url = "";
      debugPrint("whichLogin===$whichCall");
      if (whichCall == '1') {
        url = AppConstant.baseUrl + AppConstant.tenantTermsCondition;
      } else {
        url = AppConstant.baseUrl + AppConstant.landlordTermsCondition;
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint(url);
      debugPrint(response.body);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        PrivacyPolicyModel model = PrivacyPolicyModel.fromJson(jsonData);

        htmlContent.value = model.data?.content ?? "";

        updatedAt.value = model.data?.updatedAt ?? "";
      } else {
        debugPrint("Failed to load Terms Condition");
        Get.snackbar("Error", "Failed to load Terms Condition");
      }
    } catch (e) {
      debugPrint("Terms Condition Error => $e");
    } finally {
      isLoading.value = false;
    }
  }

}
