part of 'download_poster_bloc.dart';

@immutable
sealed class DownloadPosterState {}

final class DownloadPosterInitial extends DownloadPosterState {}

final class DownloadPosterLoading extends DownloadPosterState {}

final class DownloadPosterSuccess extends DownloadPosterState {
  final String message;
  final String savedFilePath;

  DownloadPosterSuccess({required this.message, required this.savedFilePath});
}

final class DownloadPosterFailure extends DownloadPosterState {
  final String errorMessage;

  DownloadPosterFailure({required this.errorMessage});

}

class PosterDownloadPermissionDenied extends DownloadPosterState {
  final String message;

  PosterDownloadPermissionDenied(this.message);
}

class ImageOpenError extends DownloadPosterState {
  final String message;

  ImageOpenError(this.message);
}

class PosterShareSuccess extends DownloadPosterState {
  final String message;
  PosterShareSuccess(this.message);
}
