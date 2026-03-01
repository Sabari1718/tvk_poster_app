part of 'create_post_bloc.dart';

@immutable
sealed class CreatePostState {}

final class CreatePostInitial extends CreatePostState {}

final class PostLoadingState extends CreatePostState {}

final class PostLoadedSuccessState extends CreatePostState {
  PostLoadedSuccessState();
}

final class PostLoadFaiureState extends CreatePostState {}

