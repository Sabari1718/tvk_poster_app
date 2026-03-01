class MyPosterResponseModel {
  final int status;
  final MyPosterResponse response;

  MyPosterResponseModel({
    required this.status,
    required this.response,
  });

  MyPosterResponseModel copyWith({
    int? status,
    MyPosterResponse? response,
  }) {
    return MyPosterResponseModel(
      status: status ?? this.status,
      response: response ?? this.response,
    );
  }

  factory MyPosterResponseModel.fromJson(Map<String, dynamic> json) {
    return MyPosterResponseModel(
      status: json['status'] ?? 0,
      response: MyPosterResponse.fromJson(json['response'] ?? {}),
    );
  }
}


class MyPosterResponse {
  final RequestData requestData;
  final List<HashTag> tags;

  MyPosterResponse({
    required this.requestData,
    required this.tags,
  });

  MyPosterResponse copyWith({
    RequestData? requestData,
    List<HashTag>? tags,
  }) {
    return MyPosterResponse(
      requestData: requestData ?? this.requestData,
      tags: tags ?? this.tags,
    );
  }

  factory MyPosterResponse.fromJson(Map<String, dynamic> json) {
    return MyPosterResponse(
      requestData: RequestData.fromJson(json['request_data'] ?? {}),
      tags: (json['tags'] as List? ?? [])
          .map((e) => HashTag.fromJson(e))
          .toList(),
    );
  }
}

class RequestData {
  final int currentPage;
  final List<PosterItem> data;
  final String firstPageUrl;
  final int from;
  final int lastPage;
  final String lastPageUrl;
  final List<PageLink> links;
  final String nextPageUrl;
  final String path;
  final int perPage;
  final String prevPageUrl;
  final int to;
  final int total;

  RequestData({
    required this.currentPage,
    required this.data,
    required this.firstPageUrl,
    required this.from,
    required this.lastPage,
    required this.lastPageUrl,
    required this.links,
    required this.nextPageUrl,
    required this.path,
    required this.perPage,
    required this.prevPageUrl,
    required this.to,
    required this.total,
  });

  RequestData copyWith({
    int? currentPage,
    List<PosterItem>? data,
    String? firstPageUrl,
    int? from,
    int? lastPage,
    String? lastPageUrl,
    List<PageLink>? links,
    String? nextPageUrl,
    String? path,
    int? perPage,
    String? prevPageUrl,
    int? to,
    int? total,
  }) {
    return RequestData(
      currentPage: currentPage ?? this.currentPage,
      data: data ?? this.data,
      firstPageUrl: firstPageUrl ?? this.firstPageUrl,
      from: from ?? this.from,
      lastPage: lastPage ?? this.lastPage,
      lastPageUrl: lastPageUrl ?? this.lastPageUrl,
      links: links ?? this.links,
      nextPageUrl: nextPageUrl ?? this.nextPageUrl,
      path: path ?? this.path,
      perPage: perPage ?? this.perPage,
      prevPageUrl: prevPageUrl ?? this.prevPageUrl,
      to: to ?? this.to,
      total: total ?? this.total,
    );
  }

  factory RequestData.fromJson(Map<String, dynamic> json) {
    return RequestData(
      currentPage: json['current_page'] ?? 0,
      data: (json['data'] as List? ?? [])
          .map((e) => PosterItem.fromJson(e))
          .toList(),
      firstPageUrl: json['first_page_url'] ?? '',
      from: json['from'] ?? 0,
      lastPage: json['last_page'] ?? 0,
      lastPageUrl: json['last_page_url'] ?? '',
      links: (json['links'] as List? ?? [])
          .map((e) => PageLink.fromJson(e))
          .toList(),
      nextPageUrl: json['next_page_url'] ?? '',
      path: json['path'] ?? '',
      perPage: json['per_page'] ?? 0,
      prevPageUrl: json['prev_page_url'] ?? '',
      to: json['to'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}


class PosterItem {
  final String title;
  final String photo;
  final int posterId;
  final String status;

  PosterItem({
    required this.title,
    required this.photo,
    required this.posterId,
    required this.status,
  });

  factory PosterItem.fromJson(Map<String, dynamic> json) {
    return PosterItem(
      title: json['title'] ?? '',
      photo: json['photo'] ?? '',
      posterId: json['poster_id'] ?? 0,
      status: json['status'] ?? '',
    );
  }
}


class PageLink {
  final String url;
  final String label;
  final bool active;

  PageLink({
    required this.url,
    required this.label,
    required this.active,
  });

  factory PageLink.fromJson(Map<String, dynamic> json) {
    return PageLink(
      url: json['url']?.toString() ?? '',
      label: json['label'] ?? '',
      active: json['active'] ?? false,
    );
  }
}


class HashTag {
  final String title;
  final int hashtagId;

  HashTag({
    required this.title,
    required this.hashtagId,
  });

  factory HashTag.fromJson(Map<String, dynamic> json) {
    return HashTag(
      title: json['title'] ?? '',
      hashtagId: json['hashtag_id'] ?? 0,
    );
  }
}

