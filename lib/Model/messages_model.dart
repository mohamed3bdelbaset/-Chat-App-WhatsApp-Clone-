class MessagesModel {
  String? messageId;
  Map? RepliedText;
  List SeenId;
  List DeliveredId;
  String SenderId;
  String ReceiverId;
  String Text;
  int TimeSent;
  String Type;
  List? Reaction;
  String? RecordDuration;
  List? Media;
  List? Listen;
  MessagesModel({
    this.messageId,
    this.RepliedText,
    required this.SeenId,
    required this.DeliveredId,
    required this.SenderId,
    required this.ReceiverId,
    required this.Text,
    required this.TimeSent,
    required this.Type,
    this.Reaction,
    this.RecordDuration,
    this.Listen,
    this.Media,
  });
  factory MessagesModel.fromJson(Map data, {String id = ''}) {
    return MessagesModel(
      messageId: id,
      SenderId: data['SenderId'],
      Text: data['Text'],
      TimeSent: data['TimeSent'],
      Type: data['Type'],
      Reaction: data['Reaction'] ?? null,
      ReceiverId: data['ReceiverId'],
      SeenId: data['SeenId'],
      DeliveredId: data['DeliveredId'],
      RepliedText: data['RepliedText'] ?? null,
      RecordDuration: data['RecordDuration'] ?? null,
      Media: data['Media'] ?? null,
      Listen: data['Listen'] ?? null,
    );
  }

  static Map<String, dynamic> toJson(MessagesModel msg) {
    return {
      "SenderId": msg.SenderId,
      "Text": msg.Text,
      "Type": msg.Type,
      "TimeSent": msg.TimeSent,
      "ReceiverId": msg.ReceiverId,
      "Reaction": msg.Reaction ?? null,
      "SeenId": msg.SeenId,
      "DeliveredId": msg.DeliveredId,
      "RepliedText": msg.RepliedText ?? null,
      "RecordDuration": msg.RecordDuration ?? null,
      "Media": msg.Media ?? null,
      "Listen": msg.Listen ?? null,
    };
  }
}
