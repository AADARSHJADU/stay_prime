import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constant.dart';

class StripeService {

  static String publishableKey = 'pk_test_51TkKo30u9CzvvNer7DpbvlCUAQlYHqfrdRLVNWqvoJTWyaSjXkAtPGUGGruy3DEhwlDnIltRn1CsvM8PCrzX3isE00XuloWnI3';
  static String secretKey = '';

  static const String pluginOrderUpdateUrl = 'https://pauwii.com/wp-json/flutter-stripe/v1/order-update';
  static const String flutterPluginSecret = 'ck_edec952595161ff0656d83c9ff1d0c1f1ce84c0b';

  /// WooCommerce API base URL
  static const String wooBaseUrl = 'https://pauwii.com/wp-json/wc/v3/orders';
  static const String consumerKey = 'ck_edec952595161ff0656d83c9ff1d0c1f1ce84c0b';
  static const String consumerSecret = 'cs_720b68a40d12c2bf2558903a56fae38e49f85d5f';

  /// Fetch Stripe credentials dynamically from API
  static Future<bool> fetchStripeKeys() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final cachedPub = prefs.getString('stripe_publishable_key');
      final cachedSec = prefs.getString('stripe_secret_key');
      if (cachedPub != null && cachedPub.isNotEmpty) {
        publishableKey = cachedPub;
      }
      if (cachedSec != null && cachedSec.isNotEmpty) {
        secretKey = cachedSec;
      }

      final url = Uri.parse('${AppConstant.baseUrl}${AppConstant.stripeKey}');
      developer.log('STRIPE: Fetching keys from $url');

      final token = prefs.getString('token') ?? '';
      final headers = {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);
      developer.log('STRIPE: stripeKey API status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['success'] == true && decoded['data'] != null) {
          final data = decoded['data'];
          final String? pubKey = data['publishableKey'] as String? ?? data['stripePublicKey'] as String?;
          final String? secKey = data['stripeSecretKey'] as String?;

          if (pubKey != null && pubKey.isNotEmpty) {
            publishableKey = pubKey;
            await prefs.setString('stripe_publishable_key', pubKey);
          }
          if (secKey != null && secKey.isNotEmpty) {
            secretKey = secKey;
            await prefs.setString('stripe_secret_key', secKey);
          }

          Stripe.publishableKey = publishableKey;
          await Stripe.instance.applySettings();
          developer.log('STRIPE: Keys loaded and applied successfully');
          return true;
        }
      }
    } catch (e) {
      // Get.snackbar(
      //   'Error',
      //   '$e',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
      developer.log('STRIPE: Error fetching keys from API: $e');
    }
    return false;
  }

  /// Initialize Stripe
  static Future<void> init() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final cachedPub = prefs.getString('stripe_publishable_key');
      final cachedSec = prefs.getString('stripe_secret_key');
      if (cachedPub != null && cachedPub.isNotEmpty) {
        publishableKey = cachedPub;
      }
      if (cachedSec != null && cachedSec.isNotEmpty) {
        secretKey = cachedSec;
      }

      Stripe.publishableKey = publishableKey;
      await Stripe.instance.applySettings();
      developer.log('STRIPE: Initialized with key: ${publishableKey.substring(0, publishableKey.length > 20 ? 20 : publishableKey.length)}...');

      // Fetch dynamic keys from API
      await fetchStripeKeys();
    } catch (e) {
      // Get.snackbar(
      //   'Error',
      //   '$e',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
      developer.log('STRIPE: Initialization error: $e');
    }
  }

  /// Create Payment Intent on Stripe
  static Future<Map<String, dynamic>> createPaymentIntent({
    required String amount,
    required String currency,
    int? wooOrderId,
  }) async {
    try {
      if (secretKey.isEmpty) {
        await fetchStripeKeys();
      }
      final body = {
        'amount': amount,
        'currency': currency,
        'payment_method_types[]': 'card',
      };

      // Attach Woo order id to metadata for webhook use
      if (wooOrderId != null) {
        body['metadata[order_id]'] = wooOrderId.toString();
      }

      final url = Uri.parse('https://api.stripe.com/v1/payment_intents');
      final response = await http.post(url, headers: {
        'Authorization': 'Bearer $secretKey',
        'Content-Type': 'application/x-www-form-urlencoded',
      }, body: body);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log('STRIPE: Payment Intent created');
        return data;
      } else {
        developer.log('STRIPE: Payment Intent failed: ${response.body}');
        throw Exception('Payment Intent creation failed');
      }
    } catch (e) {
      developer.log('STRIPE: createPaymentIntent error: $e');
      rethrow;
    }
  }

  /// Update WooCommerce Order Status
  static Future<void> updateWooOrder({
    required int orderId,
    required String status, required bool setPaid, // 'processing' or 'failed'
  }) async {
    try {
      final url = Uri.parse(pluginOrderUpdateUrl);
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'flutter-secret-key': flutterPluginSecret,
        },
        body: json.encode({
          'order_id': orderId,
          'status': status,
        }),
      );

      if (response.statusCode == 200) {
        developer.log('WooCommerce: Order $orderId updated to $status');
      } else {
        developer.log('WooCommerce: Failed to update order $orderId: ${response.body}');
      }
    } catch (e) {
      developer.log('WooCommerce: Error updating order $orderId: $e');
    }
  }


  /// Process payment via Stripe Payment Sheet
/*  static Future<Map<String, dynamic>?> processPayment({
    required double amount,
    required String currency,
    required int wooOrderId,
  }) async {
    try {
      developer.log('STRIPE: Starting payment for order $wooOrderId');

      final amountInCents = (amount * 100).toInt();

      final paymentIntentResponse = await createPaymentIntent(
        amount: amountInCents.toString(),
        currency: currency,
        wooOrderId: wooOrderId,
      );

      final clientSecret = paymentIntentResponse['client_secret'];
      if (clientSecret == null || clientSecret.isEmpty) {
        throw Exception('No client secret received');
      }

      // Initialize Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'MJE TV',
          googlePay: const PaymentSheetGooglePay(
            merchantCountryCode: 'IN',
            testEnv: true,
          ),
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(primary: Color(0xFF6DBAA2)),
          ),
        ),
      );

      // Present the sheet
      await Stripe.instance.presentPaymentSheet();

      developer.log('STRIPE: Payment sheet presented successfully');

      // ==================== NEW CODE: Get payment_method_id ====================
      final paymentIntent = await Stripe.instance.retrievePaymentIntent(clientSecret);

      final String? paymentMethodId = paymentIntent.paymentMethodId;

      if (paymentMethodId == null || paymentMethodId.isEmpty) {
        developer.log('STRIPE: WARNING - No payment_method_id found');
      } else {
        developer.log('STRIPE: Payment successful! PaymentMethod ID: $paymentMethodId');
      }
      // =====================================================================

      // Update WooCommerce order
      await updateWooOrder(
        orderId: wooOrderId,
        status: 'processing',
        setPaid: true,
      );

      // Return both success + payment_method_id
      return {
        'success': true,
        'paymentMethodId': paymentMethodId,
        'paymentIntentId': paymentIntent.id,
      };
    } on StripeException catch (e) {
      developer.log('STRIPE Exception: ${e.error.code} - ${e.error.message}');

      if (e.error.code != FailureCode.Canceled) {
        await updateWooOrder(orderId: wooOrderId, status: 'failed', setPaid: false);
      }
      return {'success': false, 'paymentMethodId': null};
    } catch (e, stack) {
      developer.log('STRIPE Error: $e\n$stack');
      await updateWooOrder(orderId: wooOrderId, status: 'failed', setPaid: false);
      return {'success': false, 'paymentMethodId': null};
    }
  }*/

  static Future<Map<String, dynamic>?> processPayment({
    required String clientSecret,     // ← Passed from your backend
    required double amount,
    required String currency,
  }) async {
    try {
      developer.log('STRIPE: Starting payment | Amount: $amount $currency');

      if (clientSecret.isEmpty) {
        throw Exception('Client secret is empty');
      }

      if (publishableKey.isEmpty) {
        await fetchStripeKeys();
      }

      // Initialize Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Stay Prime',
          googlePay: const PaymentSheetGooglePay(
            merchantCountryCode: 'IN',
            testEnv: true,
          ),
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(primary: Color(0xFF6DBAA2)),
          ),
        ),
      );

      // Present the sheet
      await Stripe.instance.presentPaymentSheet();

      developer.log('STRIPE: Payment sheet presented successfully');

      // Retrieve payment_method_id after successful payment
      final paymentIntent = await Stripe.instance.retrievePaymentIntent(clientSecret);

      final String? paymentMethodId = paymentIntent.paymentMethodId;
      final String? paymentIntentId = paymentIntent.id;

      if (paymentMethodId != null && paymentMethodId.isNotEmpty) {
        developer.log('STRIPE: Success! PaymentMethod ID: $paymentMethodId');
      } else {
        developer.log('STRIPE: Warning - payment_method_id not found');
      }

      return {
        'success': true,
        'paymentMethodId': paymentMethodId,
        'paymentIntentId': paymentIntentId,
        'clientSecret': clientSecret,
      };
    }
    on StripeException catch (e) {
      developer.log('STRIPE Exception: ${e.error.code} - ${e.error.message}');

      if (e.error.code == FailureCode.Canceled) {
        developer.log('STRIPE: User cancelled payment');
      }

      return {'success': false, 'paymentMethodId': null};
    }
    catch (e, stack) {
      developer.log('STRIPE: Unexpected error: $e\n$stack');
      return {'success': false, 'paymentMethodId': null};
    }
  }
/*  static Future<bool> processPayment({
    required double amount,
    required String currency,
    required int wooOrderId,
  }) async {
    try {
      developer.log('STRIPE: Starting payment process for order $wooOrderId');
      developer.log('STRIPE: Amount: $amount $currency');
      
      final amountInCents = (amount * 100).toInt().toString();
      developer.log('STRIPE: Amount in cents: $amountInCents');

      // Step 1: Create Payment Intent
      developer.log('STRIPE: Creating payment intent...');
      final paymentIntent = await createPaymentIntent(
        amount: amountInCents,
        currency: currency,
        wooOrderId: wooOrderId,
      );

      developer.log('STRIPE paymentIntent: $paymentIntent');
      final clientSecret = paymentIntent['client_secret'];

      if (clientSecret == null || clientSecret.isEmpty) {
        developer.log('STRIPE: ERROR - No client secret received');
        throw Exception('No client secret received from Stripe');
      }
      
      developer.log('STRIPE: Client secret received: ${clientSecret.substring(0, 20)}...');

      // Step 2: Initialize Payment Sheet
      developer.log('STRIPE: Initializing payment sheet...');
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'MJE TV',
          googlePay: const PaymentSheetGooglePay(
            merchantCountryCode: 'IN',
            testEnv: true,
          ),
          // applePay: const PaymentSheetApplePay(
          //   merchantCountryCode: 'IN',
          // ),
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Color(0xFF6DBAA2),
            ),
          ),
        ),
      );


      developer.log('STRIPE: Payment sheet initialized successfully');

      // Step 3: Present Payment Sheet
      developer.log('STRIPE: Presenting payment sheet...');
      developer.log('STRIPE: Ready to show UI');
      
      // Add small delay to let UI thread breathe
      await Future.delayed(const Duration(milliseconds: 300));

      try {
        await Stripe.instance.presentPaymentSheet();
        developer.log('STRIPE: Payment succeeded!');


        await updateWooOrder(
          orderId: wooOrderId,
          status: 'processing',
          setPaid: true,
        );

        developer.log('STRIPE: WooCommerce order $wooOrderId marked as processing & paid');
        return true;

      } on StripeException catch (e) {
        developer.log("StripeException: ${e.error.code} - ${e.error.message}");
        if (e.error.code == FailureCode.Canceled) {
          developer.log("User cancelled payment");
          return false;
        } else {
          await updateWooOrder(orderId: wooOrderId, status: 'failed', setPaid: false);
          return false;
        }
      } catch (e) {
        developer.log("Unknown error in presentPaymentSheet: $e");
        await updateWooOrder(orderId: wooOrderId, status: 'failed', setPaid: false);
        return false;
      }
    } on StripeException catch (e) {
      developer.log('STRIPE: Stripe Exception - Code: ${e.error.code}');
      developer.log('STRIPE: Stripe Exception - Message: ${e.error.message}');
      developer.log('STRIPE: Stripe Exception - LocalizedMessage: ${e.error.localizedMessage}');

      // Don't mark as failed if user cancelled
      if (e.error.code != FailureCode.Canceled) {
        await updateWooOrder(
          orderId: wooOrderId,
          status: 'failed',
          setPaid: false,
        );
      } else {
        developer.log('STRIPE: Payment cancelled by user');
      }

      return false;
    } catch (e, stackTrace) {
      developer.log('STRIPE: Payment error: $e');
      developer.log('STRIPE: Stack trace: $stackTrace');

      // Update Woo order as failed
      await updateWooOrder(
        orderId: wooOrderId,
        status: 'failed',
        setPaid: false,
      );
      return false;
    }
  }*/

  /// Optional: Payment with saved card
  static Future<bool> processPaymentWithCard({
    required double amount,
    required String currency,
    required String paymentMethodId,
    required int wooOrderId,
  }) async {
    try {
      final amountInCents = (amount * 100).toInt().toString();

      final paymentIntent = await createPaymentIntent(
        amount: amountInCents,
        currency: currency,
        wooOrderId: wooOrderId,
      );

      final url = Uri.parse(
          'https://api.stripe.com/v1/payment_intents/${paymentIntent['id']}/confirm');

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $secretKey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'payment_method': paymentMethodId},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'succeeded') {
          await updateWooOrder(
            orderId: wooOrderId,
            status: 'processing',
            setPaid: true,

          );
          developer.log('STRIPE: Saved card payment succeeded');
          return true;
        }
      }

      await updateWooOrder(
        orderId: wooOrderId,
        status: 'failed',
        setPaid: false,
      );

      developer.log('STRIPE: Saved card payment failed');
      return false;
    } catch (e) {
      developer.log('STRIPE: Error with saved card payment: $e');
      await updateWooOrder(
        orderId: wooOrderId,
        status: 'failed',
        setPaid: false,
      );
      return false;
    }
  }
}
