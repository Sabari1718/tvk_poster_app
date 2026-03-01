class CategoryPosterResponseModel {
  final int status;
  final CategoryPosterData response;

  CategoryPosterResponseModel({required this.status, required this.response});

  factory CategoryPosterResponseModel.fromJson(Map<String, dynamic> json) {
    return CategoryPosterResponseModel(
      status: json['status'] ?? 0,
      response: CategoryPosterData.fromJson(json['response'] ?? {}),
    );
  }

  CategoryPosterResponseModel copyWith({
    int? status,
    CategoryPosterData? response,
  }) {
    return CategoryPosterResponseModel(
      status: status ?? this.status,
      response: response ?? this.response,
    );
  }
}

class CategoryPosterData {
  final List<CategoryItem> categories;
  final CatPosterPagination catPosters;

  CategoryPosterData({required this.categories, required this.catPosters});

  factory CategoryPosterData.fromJson(Map<String, dynamic> json) {
    return CategoryPosterData(
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((e) => CategoryItem.fromJson(e))
          .toList(),
      catPosters: CatPosterPagination.fromJson(json['cat_posters'] ?? {}),
    );
  }

  CategoryPosterData copyWith({
    List<CategoryItem>? categories,
    CatPosterPagination? catPosters,
  }) {
    return CategoryPosterData(
      categories: categories ?? this.categories,
      catPosters: catPosters ?? this.catPosters,
    );
  }
}

class CategoryItem {
  final String title;
  final String photo;
  final int categoryId;
  final int selectedCat;

  CategoryItem({
    required this.title,
    required this.photo,
    required this.categoryId,
    required this.selectedCat,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      title: json['title']?.toString() ?? '',
      photo: json['photo']?.toString() ?? '',
      categoryId: json['category_id'] ?? 0,
      selectedCat: json['selected_cat'] ?? 0,
    );
  }
}

class CatPosterPagination {
  final int currentPage;
  final List<CatPosterItem> data;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  CatPosterPagination({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory CatPosterPagination.fromJson(Map<String, dynamic> json) {
    return CatPosterPagination(
      currentPage: json['current_page'] ?? 0,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => CatPosterItem.fromJson(e))
          .toList(),
      lastPage: json['last_page'] ?? 0,
      perPage: json['per_page'] ?? 0,
      total: json['total'] ?? 0,
      nextPageUrl: json['next_page_url']?.toString(),
      prevPageUrl: json['prev_page_url']?.toString(),
    );
  }

  CatPosterPagination copyWith({
    int? currentPage,
    List<CatPosterItem>? data,
    int? lastPage,
    int? perPage,
    int? total,
    String? nextPageUrl,
    String? prevPageUrl,
  }) {
    return CatPosterPagination(
      currentPage: currentPage ?? this.currentPage,
      data: data ?? this.data,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
      nextPageUrl: nextPageUrl ?? this.nextPageUrl,
      prevPageUrl: prevPageUrl ?? this.prevPageUrl,
    );
  }
}

class CatPosterItem {
  final String title;
  final String photo;
  final int posterId;

  CatPosterItem({
    required this.title,
    required this.photo,
    required this.posterId,
  });

  factory CatPosterItem.fromJson(Map<String, dynamic> json) {
    return CatPosterItem(
      title: json['title']?.toString() ?? '',
      photo: json['photo']?.toString() ?? '',
      posterId: json['poster_id'] ?? 0,
    );
  }
}
