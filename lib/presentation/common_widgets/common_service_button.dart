import 'package:flutter/material.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';

class CommonServiceButton extends StatelessWidget {
  const CommonServiceButton({super.key, required this.title, this.iconData});
  final String title;
  final IconData? iconData;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        backgroundColor: AppColorConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(title, style: TextStyle()),
          _build5RightArrowIcon(),
          Icon(Icons.add_box_outlined),
        ],
      ),
    );
  }

  Widget _build5RightArrowIcon() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (index) => Icon(Icons.keyboard_arrow_right_outlined),
      ),
    );
  }
}
