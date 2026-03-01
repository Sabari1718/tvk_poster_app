
// import 'dart:convert';
// import 'dart:developer';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:lotus/core/constants/api_end_point_constants.dart';
// import 'package:lotus/presentation/views/account/payment_failure_screen.dart';
// import 'package:lotus/presentation/views/account/payment_success_screen.dart';
// import 'package:payu_checkoutpro_flutter/PayUConstantKeys.dart';
// import 'package:payu_checkoutpro_flutter/payu_checkoutpro_flutter.dart';

// class PayuPaymentScreen extends StatefulWidget {
//   final String amount;
//   final String subscriptionId;

//   const PayuPaymentScreen({
//     super.key,
//     required this.amount,
//     required this.subscriptionId,
//   });

//   @override
//   State<PayuPaymentScreen> createState() => _PayuPaymentScreenState();
// }

// class _PayuPaymentScreenState extends State<PayuPaymentScreen>
//     implements PayUCheckoutProProtocol {
//   late PayUCheckoutProFlutter _checkoutPro;
//   bool _isLoading = true;
//   final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
//   String? _paymentHash; // Store hash from API

//   @override
//   void initState() {
//     super.initState();
//     _checkoutPro = PayUCheckoutProFlutter(this);
//     initiatePayment();
//   }

//   Future<void> initiatePayment() async {
//     try {
//       String? authToken = await _secureStorage.read(key: 'auth_token');
      
//       var headers = {
//         'poster_check': 'HTRF35Poster90io@#Xcv100RF',
//         'locale': 'en', // TODO: Make dynamic if needed, hardcoded as per snippet
//         'Authorization': authToken ?? '', 
//       };
      
//       var data = FormData.fromMap({
//         'locale': 'en',
//         'p1_subscription_id': widget.subscriptionId, // '1'
//         'p1_amount': widget.amount, // '299'
//       });

//       var dio = Dio();
//       // Using the constant we just added, or fallback to full URL if needed
//       var response = await dio.post(
//         ApiEndPointConstants.payUCreateOrderApi,
//         options: Options(
//           method: 'POST',
//           headers: headers,
//         ),
//         data: data,
//       );

//       if (response.statusCode == 200) {
//         _paymentHash = response.data['hash']; // Store the hash
//         _openCheckout(response.data);
//       } else {
//         print(response.statusMessage);
//         _showError('Failed to initiate payment: ${response.statusMessage}');
//       }
//     } catch (e) {
//       print('Error initiating payment: $e');
//       _showError('Error initiating payment: $e');
//     }
//   }

//   void _openCheckout(Map<String, dynamic> data) async {
//     // The API returns the params directly in the root object as per user's snippet.
//     Map<String, dynamic> paymentParamsMap = data;

//     // Detect environment from 'action' URL
//     bool isTestEnv = paymentParamsMap['action']?.contains('test') ?? true;

//     var payUPaymentParams = {
//       PayUPaymentParamKey.key: paymentParamsMap['key'],
//       PayUPaymentParamKey.transactionId: paymentParamsMap['txnid'],
//       PayUPaymentParamKey.amount: paymentParamsMap['amount'].toString(),
//       PayUPaymentParamKey.productInfo: paymentParamsMap['productinfo'],
//       PayUPaymentParamKey.firstName: paymentParamsMap['firstname'],
//       PayUPaymentParamKey.email: paymentParamsMap['email'],
//       PayUPaymentParamKey.phone: paymentParamsMap['phone'],
//       PayUPaymentParamKey.android_surl: paymentParamsMap['surl'],
//       PayUPaymentParamKey.android_furl: paymentParamsMap['furl'],
//       PayUPaymentParamKey.ios_surl: paymentParamsMap['surl'],
//       PayUPaymentParamKey.ios_furl: paymentParamsMap['furl'],
//       PayUPaymentParamKey.environment: isTestEnv ? "1" : "0", 
//       PayUPaymentParamKey.userCredential: "${paymentParamsMap['key']}:${paymentParamsMap['email']}", 
//       PayUPaymentParamKey.additionalParam: {
//         "payment": _paymentHash,
//       },
//     };

//     var payUCheckoutProConfig = {
//       PayUCheckoutProConfigKeys.primaryColor: "#00b9f5",
//       PayUCheckoutProConfigKeys.secondaryColor: "#ffffff",
//       PayUCheckoutProConfigKeys.merchantName: "Lotus Poster",
//       PayUCheckoutProConfigKeys.showExitConfirmationOnCheckoutScreen: true,
//       PayUCheckoutProConfigKeys.showExitConfirmationOnPaymentScreen: true,
//     };

//     _checkoutPro.openCheckoutScreen(
//       payUPaymentParams: payUPaymentParams,
//       payUCheckoutProConfig: payUCheckoutProConfig,
//     );
//   }

//   void _showError(String message) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
//     Navigator.pop(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: _isLoading 
//             ? const CircularProgressIndicator() 
//             : const Text('Redirecting to Payment Gateway...'),
//       ),
//     );
//   }

//   @override
//   generateHash(Map response) {
//     String? hashName = response['hashName'];
//     String? hashString = response['hashString'];
//     log("generateHash requested for: $hashName");
//     log("hashString: $hashString");

//     if (hashName == 'payment' && _paymentHash != null) {
//       log('Providing payment hash');
//       _checkoutPro.hashGenerated(hash: {"payment": _paymentHash});
//     } else {
//       // For metadata hashes like get_checkout_details, get_sdk_configuration, etc.
//       // If the backend only provides the transaction hash, we must still call 
//       // hashGenerated with an empty value to prevent the SDK from hanging.
//       log("No pre-generated hash for $hashName, sending empty map to avoid hang");
//       _checkoutPro.hashGenerated(hash: {hashName: ""});
//     }
//   }

//   @override
//   onError(Map? response) {
//     print("onError: $response");
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => PaymentFailureScreen(
//           errorMessage: response?['message'] ?? response.toString(),
//         ),
//       ),
//     );
//   }

//   @override
//   onPaymentCancel(Map? response) {
//     print("onPaymentCancel: $response");
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => const PaymentFailureScreen(
//           errorMessage: "Payment was cancelled by the user.",
//         ),
//       ),
//     );
//   }

//   @override
//   onPaymentFailure(response) {
//     print("onPaymentFailure: $response");
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => PaymentFailureScreen(
//           errorMessage: response?['error_message'] ?? "Payment failed. Please try again.",
//         ),
//       ),
//     );
//   }

//   @override
//   onPaymentSuccess(response) {
//     print("onPaymentSuccess: $response");
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => PaymentSuccessScreen(
//           amount: widget.amount,
//           transactionId: response?['txnid'] ?? "N/A",
//         ),
//       ),
//     );
//   }

// }
