class HomeResponseModel {
  final int status;
  final HomeResponseData response;

  HomeResponseModel({
    required this.status,
    required this.response,
  });

  factory HomeResponseModel.fromJson(Map<String, dynamic> json) {
    return HomeResponseModel(
      status: json['status'] ?? 0,
      response: HomeResponseData.fromJson(json['response'] ?? {}),
    );
  }
}


class HomeResponseData {
  final ProfileInfo? profileInfo;
  final String newsUrl;
  final List<dynamic> userPosters;
  final List<SimplePoster> ungalThoguthi;
  final String frameDesign;
  final List<VideoItem> videos;
  final List<dynamic> cateShowsQuote;
  final String promotionUrl;
  final List<TodayPoster> todayPosters;
  final List<SimplePoster> feedPoster;
  final List<CategoryData> categoryData;
  final List<dynamic> banners;

  HomeResponseData({
    required this.profileInfo,
    required this.newsUrl,
    required this.userPosters,
    required this.ungalThoguthi,
    required this.frameDesign,
    required this.videos,
    required this.cateShowsQuote,
    required this.promotionUrl,
    required this.todayPosters,
    required this.feedPoster,
    required this.categoryData,
    required this.banners,
  });

  factory HomeResponseData.fromJson(Map<String, dynamic> json) {
    return HomeResponseData(
      profileInfo: json['profile_info'] != null
          ? ProfileInfo.fromJson(json['profile_info'])
          : null,
      newsUrl: json['news_url'] ?? '',
      userPosters: List.from(json['user_posters'] ?? []),
      ungalThoguthi: (json['ungal_thoguthi'] as List? ?? [])
          .map((e) => SimplePoster.fromJson(e))
          .toList(),
      frameDesign: json['frame_design'] ?? '',
      videos: (json['videos'] as List? ?? [])
          .map((e) => VideoItem.fromJson(e))
          .toList(),
      cateShowsQuote: List.from(json['cate_shows_quote'] ?? []),
      promotionUrl: json['tnposter__promotion_url'] ?? '',
      todayPosters: (json['totday_posters'] as List? ?? [])
          .map((e) => TodayPoster.fromJson(e))
          .toList(),
      feedPoster: (json['feed_poster'] as List? ?? [])
          .map((e) => SimplePoster.fromJson(e))
          .toList(),
      categoryData: (json['category_data'] as List? ?? [])
          .map((e) => CategoryData.fromJson(e))
          .toList(),
      banners: List.from(json['banners'] ?? []),
    );
  }
}


class ProfileInfo {
  final String name;
  final String paymentStatus;
  final String mobile;
  final String photo;
  final String address; // ✅ Added address

  ProfileInfo({
    required this.name,
    required this.paymentStatus,
    required this.mobile,
    required this.photo,
    required this.address,
  });

  factory ProfileInfo.fromJson(Map<String, dynamic> json) {
    return ProfileInfo(
      name: json['profile_name'] ?? '',
      paymentStatus: json['payment_status']?.toString() ?? '',
      mobile: json['profile_mobile'] ?? '',
      photo: json['profile_photo'] ?? '',
      address: json['profile_address'] ?? '', // ✅ Change key if backend different
    );
  }
}

  String? get address => null;



class SimplePoster {
  final int id;
  final String photo;

  SimplePoster({
    required this.id,
    required this.photo,
  });

  factory SimplePoster.fromJson(Map<String, dynamic> json) {
    return SimplePoster(
      id: json['id'] ?? 0,
      photo: json['photo'] ?? '',
    );
  }
}


class VideoItem {
  final int id;
  final int mlaId;
  final String title;
  final String thumbnail;
  final String video;
  final String status;
  final String createdAt;
  final String downloadUrl;

  VideoItem({
    required this.id,
    required this.mlaId,
    required this.title,
    required this.thumbnail,
    required this.video,
    required this.status,
    required this.createdAt,
    required this.downloadUrl,
  });

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    return VideoItem(
      id: json['id'] ?? 0,
      mlaId: json['mla_id'] ?? 0,
      title: json['title'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      video: json['video'] ?? '',
      status: json['status']?.toString() ?? '',
      createdAt: json['created_at'] ?? '',
      downloadUrl: json['download_url'] ?? '',
    );
  }
}


class TodayPoster {
  final int id;
  final String title;
  final String photo;
  final String posterDate;
  final String todayTitle;
  final String date;

  TodayPoster({
    required this.id,
    required this.title,
    required this.photo,
    required this.posterDate,
    required this.todayTitle,
    required this.date,
  });

  factory TodayPoster.fromJson(Map<String, dynamic> json) {
    return TodayPoster(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      photo: json['photo'] ?? '',
      posterDate: json['poster_date'] ?? '',
      todayTitle: json['today_titile'] ?? '',
      date: json['date'] ?? '',
    );
  }
}

class CategoryData {
  final int id;
  final String title;
  final String photo;
  final int orderNo;

  CategoryData({
    required this.id,
    required this.title,
    required this.photo,
    required this.orderNo,
  });

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    return CategoryData(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      photo: json['photo'] ?? '',
      orderNo: json['order_no'] ?? 0,
    );
  }
}
