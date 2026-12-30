import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// In-app WebView for Stripe Checkout Sessions returned by `/common/subscriptions/create-intent`.
/// Intercepts the redirect URL containing `session_id` and returns it to the caller.
class StripeCheckoutWebViewScreen extends StatefulWidget {
  const StripeCheckoutWebViewScreen({
    super.key,
    required this.checkoutUrl,
    this.title = 'Stripe Checkout',
  });

  final String checkoutUrl;
  final String title;

  @override
  State<StripeCheckoutWebViewScreen> createState() =>
      _StripeCheckoutWebViewScreenState();
}

class _StripeCheckoutWebViewScreenState
    extends State<StripeCheckoutWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _handledRedirect = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) setState(() => _isLoading = true);
            _checkUrlForSession(url);
          },
          onPageFinished: (url) {
            if (mounted) setState(() => _isLoading = false);
            _checkUrlForSession(url);
          },
          onNavigationRequest: (request) {
            if (_checkUrlForSession(request.url)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  bool _checkUrlForSession(String url) {
    if (_handledRedirect) return true;
    final uri = Uri.tryParse(url);
    if (uri == null) return false;

    final sessionId = uri.queryParameters['session_id'];
    if (sessionId != null &&
        sessionId.isNotEmpty &&
        sessionId != '{CHECKOUT_SESSION_ID}') {
      _handledRedirect = true;
      Get.back(result: sessionId);
      return true;
    }

    if (uri.queryParameters['canceled'] == 'true' ||
        uri.queryParameters['cancelled'] == 'true') {
      _handledRedirect = true;
      Get.back(result: null);
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Get.back(result: null),
        ),
        centerTitle: true,
        title: Text(
          widget.title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Center(
              child: CircularProgressIndicator(
                color: AppColor.primaryColor,
                strokeWidth: 3,
              ),
            ),
        ],
      ),
    );
  }
}
