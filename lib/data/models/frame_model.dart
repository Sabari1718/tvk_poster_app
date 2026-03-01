class FrameModel {
  final int frameId;
  final String title;
  final String photo;

  FrameModel({
    required this.frameId,
    required this.title,
    required this.photo,
  });

  factory FrameModel.fromJson(Map<String, dynamic> json) {
    return FrameModel(
      frameId: json['frame_id'] ?? 0,
      title: json['title'] ?? '',
      photo: json['photo'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'frame_id': frameId,
      'title': title,
      'photo': photo,
    };
  }
}
