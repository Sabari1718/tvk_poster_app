import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/data/models/payment_info_model.dart';
import 'package:tvk_poster/presentation/blocs/offline_payment/offline_payment_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/common_button.dart';
import 'package:tvk_poster/presentation/views/btm_nav_bar.dart';
// Adjust import path according to your project structure

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OfflinePaymentBloc()..add(PerformOfflinePaymentEvent()),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Payment Details'),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        backgroundColor: Colors.white,
        body: BlocListener<OfflinePaymentBloc, OfflinePaymentState>(
          listener: (context, state) {
            if (state is OfflinePaymentSuccess && state.uploadSuccess == true) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const BtmNavBar()),
                (route) => false,
              );
            }
          },
          child: BlocBuilder<OfflinePaymentBloc, OfflinePaymentState>(
            builder: (context, state) {
              if (state is OfflinePaymentLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is OfflinePaymentFailure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text('Failed to load payment details'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          context.read<OfflinePaymentBloc>().add(PerformOfflinePaymentEvent());
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (state is OfflinePaymentSuccess) {
                final info = state.paymentInfoData.response.paymentInfo;
                return _buildPaymentContent(context, info);
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentContent(BuildContext context, PaymentInfo info) {
  return BlocBuilder<OfflinePaymentBloc, OfflinePaymentState>(
    builder: (context, state) {
      if (state is! OfflinePaymentSuccess) {
        return const SizedBox.shrink();
      }

      final selectedImage = state.selectedImage;
      final isUploading = state.isUploading;
      final uploadSuccess = state.uploadSuccess;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Your existing UPI Payment Card remains unchanged ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.payment, color: Colors.blue, size: 28),
                      const SizedBox(width: 12),
                      const Text(
                        'UPI Payment',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    info.messageText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 260,
                            height: 320,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: info.paymentPhoto.isNotEmpty
                                ? Image.network(
                                    info.paymentPhoto,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.qr_code_2, size: 140, color: Colors.grey),
                                  )
                                : const Icon(Icons.qr_code_2, size: 140, color: Colors.black54),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'UPI ID: ${info.paymentUpiid}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Scan to pay with any UPI app',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── Interactive Upload Receipt Section with GestureDetector ──
            GestureDetector(
              onTap: () {
                if (isUploading) return; // prevent spam taps during upload
                
                final bloc = context.read<OfflinePaymentBloc>();

                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (context) {
                    return SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                            child: Text(
                              'Upload Receipt',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ListTile(
                            leading: const Icon(Icons.photo_library_outlined, color: Colors.blue),
                            title: const Text('Choose from Gallery'),
                            onTap: () async {
                              Navigator.pop(context);
                              try {
                                final XFile? file = await ImagePicker().pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 80,
                                  maxWidth: 1200,
                                );
                                if (file != null) {
                                  bloc.add(
                                    PickReceiptEvent(image: File(file.path)),
                                  );
                                }
                              } catch (e) {
                                // You can show snackbar here if permission denied etc.
                              }
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.camera_alt_outlined, color: Colors.blue),
                            title: const Text('Take Photo'),
                            onTap: () async {
                              Navigator.pop(context);
                              try {
                                final XFile? file = await ImagePicker().pickImage(
                                  source: ImageSource.camera,
                                  imageQuality: 80,
                                  maxWidth: 1200,
                                );
                                if (file != null) {
                                  bloc.add(
                                    PickReceiptEvent(image: File(file.path)),
                                  );
                                }
                              } catch (e) {
                                // Handle camera errors / permission
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    );
                  },
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: uploadSuccess == false ? Colors.red.shade400 : Colors.grey.shade300,
                    width: uploadSuccess == false ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selectedImage == null) ...[
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: 64,
                        color: isUploading ? Colors.grey : Colors.blueGrey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isUploading ? 'Uploading...' : 'Upload Payment Receipt',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: isUploading ? Colors.grey : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tap to choose photo from gallery or camera',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          selectedImage,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Selected: ${selectedImage.path.split('/').last}',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (uploadSuccess == true)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, color: Colors.green, size: 20),
                              SizedBox(width: 6),
                              Text('Upload successful!', style: TextStyle(color: Colors.green)),
                            ],
                          ),
                        ),
                      if (uploadSuccess == false)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'Upload failed. Tap to try again.',
                            style: TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Submit button - disabled until image selected & not uploading
            SizedBox(
              width: double.infinity,
              child: CommonButton(
                title: isUploading
                    ? 'Uploading...'
                    : (selectedImage == null ? 'Select Receipt First' : 'Submit'),
                onTap: (selectedImage == null || isUploading)
                    ? (){}
                    : () {
                        context.read<OfflinePaymentBloc>().add(UploadReceiptEvent());
                      },
                bgColor: (selectedImage == null || isUploading)
                    ? Colors.grey
                    : AppColorConstants.primaryColor,
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      );
    },
  );
}
}