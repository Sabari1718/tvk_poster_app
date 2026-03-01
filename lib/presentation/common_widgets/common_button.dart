import 'package:flutter/material.dart';

class CommonButton extends StatelessWidget {
  const CommonButton({super.key, required this.title, required this.onTap, required this.bgColor});
  final String title;
  final VoidCallback onTap;
  final Color bgColor;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
      ),
      child: Text(title, style: TextStyle(fontSize: 18)),
    );
  }
}
