import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/my_frame_bloc/my_frame_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/error_view.dart';
import 'package:tvk_poster/presentation/views/edit_frame.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../../blocs/home_bloc/home_bloc.dart';
import '../../blocs/my_account_bloc/my_account_bloc.dart';

// Helper class to unify local and remote frames
class _DisplayFrame {
  final File? file;
  final String? url;

  _DisplayFrame({this.file, this.url});

  bool get isLocal => file != null;
}

class MyFrameScreen extends StatefulWidget {
  const MyFrameScreen({super.key});

  @override
  State<MyFrameScreen> createState() => _MyFrameScreenState();
}

class _MyFrameScreenState extends State<MyFrameScreen> {
  // Local state
  bool _isLocalLoading = true;
  List<_DisplayFrame> _localDisplayFrames = [];

  @override
  void initState() {
    super.initState();
    // Trigger remote fetch
    context.read<MyFrameBloc>().add(PerformMyFrameEvent());
    // Trigger local fetch
    _loadLocalFrames();
  }

  Future<void> _loadLocalFrames() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final framesDir = Directory('${directory.path}/generated_frames');

      if (await framesDir.exists()) {
        final List<File> files = framesDir
            .listSync()
            .where((item) => item.path.endsWith('.png'))
            .map((item) => File(item.path))
            .toList();

        // Sort by modification time (newest first)
        files.sort((a, b) {
          return b.lastModifiedSync().compareTo(a.lastModifiedSync());
        });

        setState(() {
          _localDisplayFrames = files
              .map((f) => _DisplayFrame(file: f))
              .toList();
          _isLocalLoading = false;
        });
      } else {
        setState(() {
          _localDisplayFrames = [];
          _isLocalLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading local frames: $e");
      setState(() {
        _isLocalLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).myFrame,
          style: const TextStyle(
            color: Colors.black,
            fontFamily: 'Poppins-Bold',
          ),
        ),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0.0,
        elevation: 0,
        actionsPadding: const EdgeInsets.only(right: 12),
        actions: [
          GestureDetector(
            onTap: () {
              final accountState = context.read<MyAccountBloc>().state;
              ProfileInfo profileInfo;
              if (accountState is MyAccountSuccess) {
                profileInfo = accountState.profileInfo;
              } else {
                final homeState = context.read<HomeBloc>().state;
                if (homeState is HomeSuccess &&
                    homeState.homeData.response.profileInfo != null) {
                  profileInfo = homeState.homeData.response.profileInfo!;
                } else {
                  profileInfo = ProfileInfo(
                    name: '',
                    paymentStatus: '',
                    mobile: '',
                    photo: '',
                    address: '',
                  );
                }
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FrameEditScreen(
                    frameUrl: '',
                    userFrameImage: profileInfo,
                    samplePoster:
                    'https://tnposter.com/quotes/tn-poster-good-things.png',
                  ),
                ),
              );
            },
            child: const Icon(Icons.edit_note_rounded),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: BlocBuilder<MyFrameBloc, MyFrameState>(
        builder: (context, state) {
          // Combine loading state logic
          // We show loading if either is loading (or maybe just if both are loading?
          // Better to show content as it arrives, so only show loader if we have NO content yet or initial load)

          List<_DisplayFrame> remoteDisplayFrames = [];

          if (state is MyFrameSuccess) {
            remoteDisplayFrames = state.myFrame.response.requestData
                .map((item) => _DisplayFrame(url: item.photo))
                .toList();
          }

          // Combine lists
          // Strategy: Show local frames first (usually most recent custom ones), then remote frames.
          final List<_DisplayFrame> allFrames = [
            ..._localDisplayFrames,
            ...remoteDisplayFrames,
          ];

          final bool isRemoteLoading = state is MyFrameLoading;
          final bool isOverallLoading = isRemoteLoading && _isLocalLoading;

          // If we have failure on remote but have local frames, we should still show local frames.
          // If we have failure on remote AND no local frames, show error.

          if (state is MyFrameFailure && _localDisplayFrames.isEmpty) {
            return ErrorView(
              message: 'Something went wrong.\nPlease try again.',
              onRetry: () {
                context.read<MyFrameBloc>().add(PerformMyFrameEvent());
                _loadLocalFrames();
              },
            );
          }

          if (isOverallLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (allFrames.isEmpty) {
            if (isRemoteLoading || _isLocalLoading) {
              // Still waiting on one of them
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.image_not_supported_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No frames found",
                    style: TextStyle(
                      fontFamily: 'Poppins-Medium',
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 32 : 12,
              vertical: isTablet ? 32 : 12,
            ),
            child: Column(
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: allFrames.length, // ✅ last frame removed
                  itemBuilder: (context, index) {
                    final frame = allFrames[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => _UnifiedFrameViewer(
                              frames: allFrames,
                              initialIndex: index,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: frame.isLocal
                              ? Align(
                            alignment: Alignment.bottomCenter,
                            child: Image.file(
                              File(frame.file!.path),
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                            ),
                          )
                              : Align(
                            alignment: Alignment.bottomCenter,
                            child: Image.network(
                              frame.url!,
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                              errorBuilder:
                                  (context, error, stackTrace) =>
                              const Icon(Icons.error),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UnifiedFrameViewer extends StatelessWidget {
  final List<_DisplayFrame> frames;
  final int initialIndex;

  const _UnifiedFrameViewer({required this.frames, required this.initialIndex});

  @override
  Widget build(BuildContext context) {
    final pageController = PageController(initialPage: initialIndex);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("My Frame", style: TextStyle(color: Colors.white)),
      ),
      body: PhotoViewGallery.builder(
        scrollPhysics: const BouncingScrollPhysics(),
        builder: (BuildContext context, int index) {
          final frame = frames[index];

          return PhotoViewGalleryPageOptions.customChild(
            initialScale: PhotoViewComputedScale.contained,
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 2,
            heroAttributes: PhotoViewHeroAttributes(
              tag: frame.isLocal ? frame.file!.path : frame.url!,
            ),
            child: _FrameImageView(
              // Using a placeholder background for now matching the design
              imageUrl: 'https://tnposter.com/quotes/tn-poster-good-things.png',
              frame: frame,
            ),
          );
        },
        itemCount: frames.length,
        loadingBuilder: (context, event) =>
        const Center(child: CircularProgressIndicator(color: Colors.white)),
        pageController: pageController,
      ),
    );
  }
}

class _FrameImageView extends StatelessWidget {
  const _FrameImageView({required this.imageUrl, required this.frame});

  final String imageUrl;
  final _DisplayFrame frame;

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
            frame.isLocal
                ? Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Image.file(frame.file!, fit: BoxFit.cover),
            )
                : Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Image.network(frame.url!, fit: BoxFit.cover),
            ),
          ],
        ),
      ),
    );
  }
}
