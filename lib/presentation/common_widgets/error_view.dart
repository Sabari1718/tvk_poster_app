import 'package:flutter/material.dart';

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final bool showAnimation;

  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.showAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showAnimation)
                Icon(
                  Icons.error_outline,
                  size: 120,
                  color: Colors.redAccent,
                ),

              const SizedBox(height: 10),

              // Message - exact error from API
              SelectableText(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 20),

              // Retry Button
              ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "Retry",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
