// lib/widgets/visiting_card_gallery.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:tvk_poster/data/models/feed_poster_response_model.dart';
import 'package:tvk_poster/data/models/my_frame_model.dart';
import 'package:tvk_poster/presentation/cubit/business_photo_view_cubit/business_photo_viewer_cubit.dart';

class BusinessPhotoViewer extends StatelessWidget {
  const BusinessPhotoViewer({
    super.key,
    this.isFrameImage = false,
    this.frameUrls = const [],
  });

  final bool isFrameImage;
  final List<FrameItem> frameUrls;

  @override
  Widget build(BuildContext context) {
    final pageController = PageController(
      initialPage: context.read<BusinessPhotoViewerCubit>().state,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: () {
            context.read<BusinessPhotoViewerCubit>().onPageChanged(0);
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        title: BlocSelector<BusinessPhotoViewerCubit, int, int>(
          selector: (index) => index,
          builder: (context, currentIndex) => Text(
            '${currentIndex + 1} / ${frameUrls.length}',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
      body: PhotoViewGallery.builder(
        pageController: pageController,
        onPageChanged: (i) =>
            context.read<BusinessPhotoViewerCubit>().onPageChanged(i),
        itemCount: frameUrls.length,
        builder: (context, index) {
          return PhotoViewGalleryPageOptions.customChild(
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 3,
            heroAttributes: PhotoViewHeroAttributes(
              tag: frameUrls[index].photo,
            ),
            child: _FrameImageView(
              imageUrl: 'https://tnposter.com/quotes/tn-poster-good-things.png',
              frameUrl: frameUrls[index].photo,
            ),
          );
        },
        scrollPhysics: const BouncingScrollPhysics(),
        backgroundDecoration: const BoxDecoration(color: Colors.black),
      ),
    );
  }
}

class _FrameImageView extends StatelessWidget {
  const _FrameImageView({required this.imageUrl, required this.frameUrl});

  final String imageUrl;
  final String frameUrl;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: Stack(
          children: [
            /// Background Image
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              },
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.error, color: Colors.red),
            ),

            /// Frame Overlay
            Image.network(frameUrl, fit: BoxFit.cover),
          ],
        ),
      ),
    );
  }
}
