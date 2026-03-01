part of 'product_post_bloc.dart';

@immutable
sealed class ProductPostState {}

final class ProductPostInitial extends ProductPostState {}

final class ProductPostLoading extends ProductPostState {}

final class ProductPostSuccess extends ProductPostState {
  final String message;

  ProductPostSuccess({required this.message});
}

final class ProductPostFailure extends ProductPostState {
  final String message;

  ProductPostFailure({required this.message});
}

final class ProductPostPermissionDenied extends ProductPostState {
  final String message;

  ProductPostPermissionDenied({required this.message});
}

final class ImageOpenError extends ProductPostState {
  final String message;

  ImageOpenError({required this.message});
}

class ProductPostImagePicked extends ProductPostState {
  final File? userImage;

  ProductPostImagePicked({this.userImage});
}
