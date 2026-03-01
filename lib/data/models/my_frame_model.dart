class FrameResponseModel {
  final int status;
  final FrameResponse response;

  FrameResponseModel({
    required this.status,
    required this.response,
  });

  factory FrameResponseModel.fromJson(Map<String, dynamic> json) {
    return FrameResponseModel(
      status: json['status'] ?? 0,
      response: FrameResponse.fromJson(json['response'] ?? {}),
    );
  }
}

class FrameResponse {
  final List<FrameItem> requestData;
  final List<FrameImage> frameImages;

  FrameResponse({
    required this.requestData,
    required this.frameImages,
  });

  factory FrameResponse.fromJson(Map<String, dynamic> json) {
    return FrameResponse(
      requestData: (json['request_data'] as List? ?? [])
          .map((e) => FrameItem.fromJson(e))
          .toList(),
      frameImages: (json['frame_images'] as List? ?? [])
          .map((e) => FrameImage.fromJson(e))
          .toList(),
    );
  }
}


class FrameItem {
  final int frameId;
  final String title;
  final String photo;
  final String status;

  FrameItem({
    required this.frameId,
    required this.title,
    required this.photo,
    required this.status,
  });

  factory FrameItem.fromJson(Map<String, dynamic> json) {
    return FrameItem(
      frameId: json['frame_id'] ?? 0,
      title: json['title']?.toString() ?? '',
      photo: json['photo'] ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class FrameImage {
  final int position;
  final String image;

  FrameImage({
    required this.position,
    required this.image,
  });

  factory FrameImage.fromJson(Map<String, dynamic> json) {
    return FrameImage(
      position: int.tryParse(json['position']?.toString() ?? '') ?? 0,
      image: json['image'] ?? '',
    );
  }
}
