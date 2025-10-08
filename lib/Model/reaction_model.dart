class ReactionModel {
  String Text;
  String TextMakerId;

  ReactionModel({required this.TextMakerId, required this.Text});

  factory ReactionModel.fromJson(Map data) {
    return ReactionModel(TextMakerId: data['TextMakerId'], Text: data['Text']);
  }

  static Map<String, dynamic> toJson(ReactionModel model) {
    return {"TextMakerId": model.TextMakerId, "Text": model.Text};
  }
}
