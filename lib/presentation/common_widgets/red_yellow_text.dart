import 'package:flutter/material.dart';

class RedYellowText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final double? width;

  const RedYellowText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.width,
  });

  @override
  Widget build(BuildContext context) {

    Widget textWidget = Text(
      text,
      textAlign: textAlign,
      overflow: TextOverflow.ellipsis,
      style: (style ?? const TextStyle()).copyWith(
        color: Colors.black, // ✅ GLOBAL BLACK COLOR
      ),
    );

    if (width != null) {
      textWidget = SizedBox(
        width: width,
        child: textWidget,
      );
    }

    return textWidget; // ✅ ShaderMask REMOVED
  }
}