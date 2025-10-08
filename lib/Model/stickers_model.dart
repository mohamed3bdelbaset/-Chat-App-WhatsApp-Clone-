class StickersModel {
  String imageUrl;

  StickersModel({required this.imageUrl});

  factory StickersModel.fromJson(Map data) {
    return StickersModel(imageUrl: data['imageUrl']);
  }
}
