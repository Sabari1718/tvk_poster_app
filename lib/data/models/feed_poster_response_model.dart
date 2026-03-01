class FeedPosterResponseModel {
  final int status;
  final FeedPosterResponse response;

  FeedPosterResponseModel({
    required this.status,
    required this.response,
  });

  factory FeedPosterResponseModel.fromJson(Map<String, dynamic> json) {
    return FeedPosterResponseModel(
      status: json['status'] ?? 0,
      response: FeedPosterResponse.fromJson(json['response'] ?? {}),
    );
  }
}


class FeedPosterResponse {
  final List<FeedPosterModel> feedPoster;

  FeedPosterResponse({
    required this.feedPoster,
  });

  factory FeedPosterResponse.fromJson(Map<String, dynamic> json) {
    return FeedPosterResponse(
      feedPoster: (json['feed_poster'] as List<dynamic>? ?? [])
          .map((e) => FeedPosterModel.fromJson(e))
          .toList(),
    );
  }
}


class FeedPosterModel {
  final int id;
  final String photo;

  FeedPosterModel({
    required this.id,
    required this.photo,
  });

  factory FeedPosterModel.fromJson(Map<String, dynamic> json) {
    return FeedPosterModel(
      id: json['id'] ?? 0,
      photo: json['photo']?.toString() ?? '',
    );
  }
}
