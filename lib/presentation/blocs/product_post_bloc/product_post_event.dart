part of 'product_post_bloc.dart';

@immutable
sealed class ProductPostEvent {}

final class ProductPostDownloadBtnClicked extends ProductPostEvent {
  final GlobalKey previewContainer;

  ProductPostDownloadBtnClicked(
      this.previewContainer,
      );
}

final class OpenImageEvent extends ProductPostEvent {}


final class ProductPostTopAddPhotoBtnClicked extends ProductPostEvent {}


