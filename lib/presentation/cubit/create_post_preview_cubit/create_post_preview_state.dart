part of 'create_post_preview_cubit.dart';




@immutable
abstract class CreatePostPreviewState {}

class CreatePostPreviewInitial extends CreatePostPreviewState {}

class CreatePostPreviewSelected extends CreatePostPreviewState {
  final File selectedFile;

  CreatePostPreviewSelected(this.selectedFile);
}
