class TodayPosterResponse {
  final List<ViewAllTodayPoster> todayPosters;
  final Map<String, String> hashtagArr;
  final String? searchTag;

  TodayPosterResponse({
    required this.todayPosters,
    required this.hashtagArr,
    this.searchTag, required List feedPosters,
  });

  factory TodayPosterResponse.fromJson(Map<String, dynamic> json) {
    return TodayPosterResponse(
      todayPosters: (json['totday_posters'] as List<dynamic>? ?? [])
          .map((e) =>
          ViewAllTodayPoster.fromJson(e as Map<String, dynamic>))
          .toList(),
      hashtagArr: json['hashtag_arr'] != null
          ? Map<String, String>.from(json['hashtag_arr'])
          : {},
      searchTag: json['search_tag'], feedPosters: [],
    );
  }

  List<ViewAllTodayPoster> get feedPosters => todayPosters;

  Map<String, dynamic> toJson() {
    return {
      'totday_posters':
      todayPosters.map((e) => e.toJson()).toList(),
      'hashtag_arr': hashtagArr,
      'search_tag': searchTag,
    };
  }
}

class ViewAllTodayPoster {
  final String title;
  final String todayPosterId;
  final String photo;
  final DateTime? posterDate;

  ViewAllTodayPoster({
    required this.title,
    required this.todayPosterId,
    required this.photo,
    this.posterDate,
  });

  factory ViewAllTodayPoster.fromJson(
      Map<String, dynamic> json) {
    return ViewAllTodayPoster(
      title: json['title'] ?? '',
      todayPosterId: json['today_poster_id'] ?? '',
      photo: json['photo'] ?? '',
      posterDate: json['poster_date'] != null
          ? DateTime.tryParse(json['poster_date'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'today_poster_id': todayPosterId,
      'photo': photo,
      'poster_date': posterDate?.toIso8601String(),
    };
  }
}