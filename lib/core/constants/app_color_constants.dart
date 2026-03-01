import 'package:flutter/material.dart';

class AppColorConstants {

  /// ✅ TVK RED COLOR
  static final Color primaryColor = Color(0xFFD50000);

  static final Color primaryColorGrey =
  Color.fromARGB(255, 245, 199, 205);

  static final Color secondaryColor = Color(0xFF00A650);
  static final Color blackColorText = Colors.black;
  static final Color whiteColorText = Colors.white;
  static final Color backgroundColor = Colors.white;

  Color hexToColor(String hex) {
    hex = hex.replaceAll("#", "");
    if (hex.length == 6) hex = "FF$hex";
    return Color(int.parse(hex, radix: 16));
  }
}