import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:tvk_poster/presentation/common_widgets/red_yellow_text.dart';

class AccountHeader extends StatelessWidget {
  const AccountHeader({
    super.key,
    this.imageUrl,
    required this.userName,
    required this.userEmail,
    required this.onEdit,
  });
  final String? imageUrl;
  final String userName;
  final String userEmail;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CachedNetworkImage(
          imageUrl: imageUrl!,
          imageBuilder: (context, imageProvider) =>
              CircleAvatar(radius: 50, backgroundImage: imageProvider),
          placeholder: (_, __) =>
              CircleAvatar(radius: 50, backgroundColor: Colors.grey.shade300),
          errorWidget: (_, __, ___) => CircleAvatar(
            radius: 50,
            backgroundImage: const AssetImage('assets/images/app_logo.png'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RepaintBoundary(
                child: RedYellowText(
                  text: userName[0].toUpperCase() + userName.substring(1),
                  style: const TextStyle(
                    fontSize: 18,
                    fontFamily: 'Poppins-Medium',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              RepaintBoundary(
                child: RedYellowText(
                  text: userEmail,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: 'Poppins-Regular',
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_note_rounded)),
      ],
    );
  }
}
