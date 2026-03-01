import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/presentation/views/account/subscription_screen.dart';
import 'package:tvk_poster/presentation/views/edit_frame.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/core/models/editor_callbacks/pro_image_editor_callbacks.dart';
import 'package:pro_image_editor/features/main_editor/main_editor.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/download_poster_bloc/download_poster_bloc.dart';
import 'package:tvk_poster/presentation/blocs/user_frame_bloc/user_frame_bloc.dart';
import 'package:tvk_poster/presentation/cubit/poster_editor/poster_editor_cubit.dart';
import 'package:tvk_poster/core/local_storage/local_storage_service.dart';
import 'package:tvk_poster/presentation/views/auth/login_screen.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/poster_section.dart';
import 'package:tvk_poster/core/service/review_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Helper to unify remote and local frames
class _UnifiedFrame {
  final String path; // URL or File path
  final bool isLocal;

  _UnifiedFrame({required this.path, required this.isLocal});
}

class PosterDownloadScreen extends StatefulWidget {
  const PosterDownloadScreen({
    super.key,
    this.imageUrl,
    this.fileImage,
    required this.isCreatePoster,
  });
  final String? imageUrl;
  final File? fileImage;
  final bool isCreatePoster;

  @override
  State<PosterDownloadScreen> createState() => _PosterDownloadScreenState();
}

class _PosterDownloadScreenState extends State<PosterDownloadScreen> {
  final GlobalKey _globalKey = GlobalKey();
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  List<File> _localFrames = [];
  List<File?> _overlayImages = [null, null, null]; // New for previews
  int _selectedFrameIndex = 0; // Local state selection

  @override
  void initState() {
    super.initState();
    context.read<PosterEditorCubit>().clearImage();
    // Trigger the initial frame fetch
    context.read<UserFrameBloc>().add(FetchUserFramesEvent());
    _loadLocalFrames();
    _loadOverlayImages(); // Load overlays
  }

  Future<void> _loadOverlayImages() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final List<File?> loaded = [];
      for (int i = 0; i < 3; i++) {
        final file = File('${directory.path}/overlay_$i.png');
        if (await file.exists()) {
          loaded.add(file);
        } else {
          loaded.add(null);
        }
      }
      setState(() {
        _overlayImages = loaded;
      });
    } catch (e) {
      debugPrint("Error loading overlays: $e");
    }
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
          _localFrames = files;
        });
      }
    } catch (e) {
      debugPrint("Error loading frames: $e");
    }
  }

  List<_UnifiedFrame> _buildAllFrames(UserFrameState? frameState) {
    List<_UnifiedFrame> allFrames = [];
    for (var f in _localFrames) {
      allFrames.add(_UnifiedFrame(path: f.path, isLocal: true));
    }
    if (frameState is UserFrameSuccess) {
      for (var fr in frameState.frameData) {
        allFrames.add(_UnifiedFrame(path: fr.photo, isLocal: false));
      }
    }
    return allFrames;
  }

  /// Returns the frame URL for the currently selected frame index (clamped).
  /// Used when opening EditFrameScreen so the correct frame is edited.
  String? _getSelectedFrameUrl() {
    final frameState = context.read<UserFrameBloc>().state;
    final allFrames = _buildAllFrames(frameState);
    if (allFrames.isEmpty) return null;
    final effectiveIndex = _selectedFrameIndex >= allFrames.length
        ? allFrames.length - 1
        : _selectedFrameIndex;
    if (effectiveIndex < 0) return null;
    return allFrames[effectiveIndex].path;
  }

  Future<void> _openEditFrameScreen(String frameUrl) async {
    final prefs = await SharedPreferences.getInstance();
    final savedProfilePath = prefs.getString('saved_profile_image') ?? '';
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FrameEditScreen(
          frameUrl: frameUrl,
          userFrameImage: ProfileInfo(
            name: '',
            paymentStatus: '',
            mobile: '',
            photo: savedProfilePath,
            address: '',
          ),
          samplePoster: widget.imageUrl,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    await _loadOverlayImages();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final isTablet = screenWidth > 600;
    // Same as edit frame: poster area uses full available width (after padding)
    const double horizontalPadding = 24.0; // 12 each side
    final double availableWidth = screenWidth - horizontalPadding;
    // Frame banner ratio (220/1024) - reserve height for poster + frame + buttons to avoid overflow
    const double frameBannerRatio = 220 / 1024;
    final double posterSectionHeight = availableWidth * (1 + frameBannerRatio) + 90;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).download,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0.0,
        actions: [
          Platform.isAndroid ? TextButton(
            onPressed: () {
              final frameUrl = _getSelectedFrameUrl();
              if (frameUrl != null) {
                _openEditFrameScreen(frameUrl);
              }
            },
            child: Text(
              "Edit Frame",
              style: TextStyle(
                color: AppColorConstants.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ) : SizedBox.shrink(),
          const SizedBox(width: 8),
        ],
      ),

      body: BlocListener<DownloadPosterBloc, DownloadPosterState>(
        listener: (context, state) {
          if (state is DownloadPosterSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                action: SnackBarAction(
                  label: 'Open',
                  onPressed: () {
                    context.read<DownloadPosterBloc>().add(OpenImageEvent());
                  },
                ),
              ),
            );
            ReviewService.maybeRequestReview();
          } else if (state is DownloadPosterFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
          } else if (state is PosterDownloadPermissionDenied) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is ImageOpenError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is PosterShareSuccess) {
            ReviewService.maybeRequestReview();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SubscriptionScreen(),
              ),
            );
            // Dismiss loading indicator if it was showing? But bloc builder handles loading view removal.
            // Just show success message if needed, or nothing since system share sheet opens.
            // Maybe just log or small toast.
          }
        },
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12, top: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: posterSectionHeight,
                    child: BlocBuilder<PosterEditorCubit, Uint8List?>(
                      builder: (context, cubitState) {
                        return BlocBuilder<UserFrameBloc, UserFrameState>(
                          builder: (context, frameState) {
                            // Build the merged list
                            List<_UnifiedFrame> allFrames = [];

                          // 1. Add Local Frames
                          for (var f in _localFrames) {
                            allFrames.add(
                              _UnifiedFrame(path: f.path, isLocal: true),
                            );
                          }

                          // 2. Add Remote Frames from Bloc
                          if (frameState is UserFrameSuccess) {
                            for (var fr in frameState.frameData) {
                              allFrames.add(
                                _UnifiedFrame(path: fr.photo, isLocal: false),
                              );
                            }
                          }

                          // Use effective selected index (clamp without mutating state)
                          final effectiveSelectedIndex = allFrames.isEmpty
                              ? 0
                              : (_selectedFrameIndex >= allFrames.length
                                  ? allFrames.length - 1
                                  : _selectedFrameIndex);
                          String? frameUrl;

                          if (allFrames.isNotEmpty) {
                            frameUrl = allFrames[effectiveSelectedIndex].path;
                          } else {
                            if (frameState is UserFrameLoading) {
                              frameUrl = null;
                            } else {
                              // Fallback url
                              frameUrl =
                                  'https://tnposter.com/frame/ybTpZn5cngyx5kHCjHG0Rxx2UW8ByKbjopApSKmx.png';
                            }
                          }

                          // Collect overlay paths for preview
                          List<String> previewOverlays = [];
                          for (var f in _overlayImages) {
                            if (f != null) previewOverlays.add(f.path);
                          }

                          return PosterSectionWithActionBtn(
                            isFilePost: widget.isCreatePoster,
                            fileImage: widget.fileImage,
                            imageUrl: widget.imageUrl,
                            isTablet: isTablet,
                            frameUrl: frameUrl,
                            screenWidth: availableWidth,
                            editedImageBytes: cubitState,
                            overlayImages: previewOverlays, // Pass to widget

                            globalKey: _globalKey,
                            isNeedEdit: widget.isCreatePoster ? true : false,
                            editBtnOnPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => widget.isCreatePoster
                                      ? ProImageEditor.file(
                                          widget.fileImage,
                                          callbacks: ProImageEditorCallbacks(
                                            onImageEditingComplete:
                                                (Uint8List bytes) async {
                                                  context
                                                      .read<PosterEditorCubit>()
                                                      .setEditedImage(bytes);
                                                  Navigator.pop(context);
                                                },
                                          ),
                                        )
                                      : cubitState != null
                                      ? ProImageEditor.memory(
                                          cubitState,
                                          callbacks: ProImageEditorCallbacks(
                                            onImageEditingComplete:
                                                (Uint8List bytes) async {
                                                  context
                                                      .read<PosterEditorCubit>()
                                                      .setEditedImage(bytes);
                                                  Navigator.pop(context);
                                                },
                                          ),
                                        )
                                      : ProImageEditor.network(
                                          widget.imageUrl!,
                                          callbacks: ProImageEditorCallbacks(
                                            onImageEditingComplete:
                                                (Uint8List bytes) async {
                                                  context
                                                      .read<PosterEditorCubit>()
                                                      .setEditedImage(bytes);
                                                  Navigator.pop(context);
                                                },
                                          ),
                                        ),
                                ),
                              );
                            },
                            onSharePressed: () async {
                              String? authValue = await secureStorage.read(
                                key: 'auth_token',
                              );

                              // Check if user needs to sign in
                              if (authValue == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please Sign in the app to share posters.",
                                    ),
                                  ),
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
                                  ),
                                );
                                return;
                              }

                              bool needsWatermark = true;
                              if (Platform.isAndroid) {
                                String? paymentStatus =
                                    await LocalStorageService()
                                        .getPaymentStatus();
                                if (paymentStatus == "2") {
                                  needsWatermark = false; // Paid user
                                }
                              }

                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (_globalKey.currentContext == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Error: Unable to capture image. Please try again.',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                // Collect overlay paths
                                List<String> overlays = [];
                                for (var f in _overlayImages) {
                                  if (f != null) overlays.add(f.path);
                                }

                                context.read<DownloadPosterBloc>().add(
                                  ShareButtonClickEvent(
                                    globalKey: _globalKey,
                                    needsWatermark: needsWatermark,
                                    frameUrl: frameUrl,
                                    imageUrl: widget.imageUrl,
                                    editedImageBytes: cubitState,
                                    croppedFile: widget.fileImage,
                                    overlayImages: overlays, // Pass overlays
                                  ),
                                );
                              });
                            },
                            onPressed: () async {
                              String? authValue = await secureStorage.read(
                                key: 'auth_token',
                              );

                              // Check payment status
                              if (authValue == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please Sign in the app to download posters.",
                                    ),
                                  ),
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
                                  ),
                                );
                                return;
                              }

                              if (Platform.isAndroid) {
                                String? paymentStatus =
                                    await LocalStorageService()
                                        .getPaymentStatus();
                                if (paymentStatus != "2") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          SubscriptionScreen(),
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Please subscribe to download posters.",
                                      ),
                                    ),
                                  );
                                  return;
                                }
                              }

                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (_globalKey.currentContext == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Error: Unable to capture image. Please try again.',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                // Collect overlay paths
                                List<String> overlays = [];
                                for (var f in _overlayImages) {
                                  if (f != null) overlays.add(f.path);
                                }

                                context.read<DownloadPosterBloc>().add(
                                  DownloadButtonClickEvent(
                                    imageUrl: widget.imageUrl,
                                    editedImageBytes: cubitState,
                                    croppedFile: widget.fileImage,
                                    globalKey: _globalKey,
                                    frameUrl: frameUrl,
                                    overlayImages: overlays, // Pass overlays
                                  ),
                                );
                              });
                            },
                          );
                        },
                      );
                    },
                  ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Frames',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Poppins-Medium',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: BlocBuilder<UserFrameBloc, UserFrameState>(
                      builder: (context, state) {
                        // Construct the same merged list in here
                        List<_UnifiedFrame> allFrames = [];

                        // 1. Add Local Frames
                        for (var f in _localFrames) {
                          allFrames.add(
                            _UnifiedFrame(path: f.path, isLocal: true),
                          );
                        }

                        // 2. Add Remote Frames from Bloc
                        if (state is UserFrameSuccess) {
                          for (var fr in state.frameData) {
                            allFrames.add(
                              _UnifiedFrame(path: fr.photo, isLocal: false),
                            );
                          }
                        }

                        if (state is UserFrameLoading && allFrames.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (allFrames.isNotEmpty) {
                          return GridView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 1.0,
                                ),
                            itemCount:
                                 Platform.isAndroid ? allFrames.length + 1 : allFrames.length, // +1 for Edit Frame
                            itemBuilder: (context, index) {
                              // Effective selected index (clamped) - same as used for display and Edit Frame
                              final effectiveIndex = allFrames.isEmpty
                                  ? 0
                                  : (_selectedFrameIndex >= allFrames.length
                                      ? allFrames.length - 1
                                      : _selectedFrameIndex);

                              /// 🔹 EDIT FRAME (LAST ITEM)
                              if (index == allFrames.length) {
                                final selectedUrl = allFrames.isNotEmpty
                                    ? allFrames[effectiveIndex].path
                                    : null;
                                return GestureDetector(
                                  onTap: () {
                                    if (selectedUrl != null) {
                                      _openEditFrameScreen(selectedUrl);
                                    }
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.grey.shade700,
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          _localFrames.isNotEmpty
                                              ? Icons.edit
                                              : Icons.add,
                                          size: 26,
                                          color: Colors.grey.shade700,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _localFrames.isNotEmpty
                                              ? 'Edit Frame'
                                              : 'Create Frame',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              /// 🔹 NORMAL FRAME ITEMS
                              final frame = allFrames[index];
                              final isSelected = effectiveIndex == index;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedFrameIndex = index;
                                  });
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.green
                                              : Colors.grey.shade700,
                                          width: 1,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: frame.isLocal
                                            ? Align(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: Image.file(
                                                  File(frame.path),
                                                  width: double.infinity,
                                                  fit: BoxFit.fitWidth,
                                                ),
                                              )
                                            : Align(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: Image.network(
                                                  frame.path,
                                                  width: double.infinity,
                                                  fit: BoxFit.fitWidth,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) => const Icon(
                                                        Icons.error,
                                                      ),
                                                ),
                                              ),
                                      ),
                                    ),
                                    if (isSelected)
                                      Container(
                                        width: double.infinity,
                                        height: 127,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          color: Colors.black26,
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.done,
                                            color: Colors.white,
                                            size: 36,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          );
                        } else {
                          if (state is UserFrameFailure) {
                            return const Center(
                              child: Text('Failed to load frames'),
                            );
                          }
                          // If still empty but no failure yet (maybe just started), show nothing or loader handled above
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            BlocBuilder<UserFrameBloc, UserFrameState>(
              builder: (context, state) {
                // Only show fullscreen loader if we have NO frames at all
                if (state is UserFrameLoading && _localFrames.isEmpty) {
                  return Container(
                    color: Colors.black26,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            BlocBuilder<DownloadPosterBloc, DownloadPosterState>(
              builder: (context, state) {
                if (state is DownloadPosterLoading) {
                  return Container(
                    color: Colors.black26,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
