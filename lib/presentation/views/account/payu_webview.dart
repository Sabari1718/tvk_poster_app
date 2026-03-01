import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PayUWebView extends StatefulWidget {
  final String htmlData;
  final String? txnid;

  const PayUWebView({super.key, required this.htmlData, this.txnid});

  @override
  State<PayUWebView> createState() => _PayUWebViewState();
}

class _PayUWebViewState extends State<PayUWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _handledResult = false; // 🔐 prevent double pop
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final Dio _dio = Dio();

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            debugPrint("Page Started: $url");
            if (mounted) setState(() => _isLoading = true);
            if (_checkAndHandleInterception(url)) {
              _controller.loadRequest(Uri.parse('about:blank'));
            }
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onUrlChange: (change) {
            final url = change.url;
            debugPrint("URL Change: $url");
            if (url != null) {
              if (_checkAndHandleInterception(url)) {
                _controller.loadRequest(Uri.parse('about:blank'));
              }
            }
          },
          onNavigationRequest: (request) async {
            final url = request.url;
            debugPrint("Navigation Request: $url");

            if (_handledResult) {
              return NavigationDecision.prevent;
            }

            // 🔥 HANDLE UPI INTENT & OTHER APP SCHEMES
            if (url.startsWith('upi://') ||
                url.startsWith('phonepe://') ||
                url.startsWith('paytmmp://') ||
                url.startsWith('gpay://') ||
                url.startsWith('tez://')) {
              try {
                final uri = Uri.parse(url);
                debugPrint("Attempting to launch UPI: $url");
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (e) {
                debugPrint("Error launching UPI app: $e");
              }
              return NavigationDecision.prevent;
            }

            if (_checkAndHandleInterception(url)) {
              _controller.loadRequest(Uri.parse('about:blank'));
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadHtmlString(widget.htmlData);
  }

  bool _checkAndHandleInterception(String url) {
    debugPrint("Checking Interception for: $url");
    if (_handledResult) return false;

    // ✅ PAYMENT SUCCESS
    if (url.contains('/p1-payu-success') || url.contains('payu-success')) {
      debugPrint("MATCHED SUCCESS URL: $url");
      _handledResult = true;
      _handlePaymentResult(url, true);
      return true;
    }

    // ❌ PAYMENT FAILURE
    if (url.contains('/p1-payu-failure') || url.contains('payu-failure')) {
      debugPrint("MATCHED FAILURE URL: $url");
      _handledResult = true;
      _handlePaymentResult(url, false);
      return true;
    }

    return false;
  }

  Future<void> _handlePaymentResult(String url, bool isSuccess) async {
    debugPrint("ENTERING _handlePaymentResult with url: $url");

    if (mounted) setState(() => _isLoading = true);

    try {
      String? authToken = await _secureStorage.read(key: 'auth_token');

      final apiUrl = url.contains('/p1-payu-success')
          ? 'https://lotusposter.in/api/p1-payu-success'
          : 'https://lotusposter.in/api/p1-payu-failure';

      final response = await _dio.post(
        apiUrl,
        data: FormData.fromMap({'txnid': widget.txnid}),
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'locale': 'en',
            'Authorization': authToken ?? '',
          },
        ),
      );

      debugPrint("Payment Confirmation API Response: ${response.statusCode}");

      if (mounted) {
        Navigator.pop(context, isSuccess);
      }
    } catch (e) {
      debugPrint("Error confirming payment result: $e");
      if (mounted) {
        Navigator.pop(context, false);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool> _onWillPop() async {
    // ❌ Do NOT allow back navigation during payment
    return !_isLoading;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 🚫 completely disables system back
      onPopInvoked: (didPop) {
        // Do nothing → prevents system back navigation
        debugPrint("System back blocked during payment");
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Secure Payment"),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              if (!_handledResult) {
                Navigator.pop(context, false);
              }
            },
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
