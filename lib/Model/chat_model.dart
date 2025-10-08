class ChatModel {
  String chatId;
  String LastMessage;
  int TimeSent;

  ChatModel({
    required this.chatId,
    required this.TimeSent,
    required this.LastMessage,
  });

  factory ChatModel.fromJson(Map data, {String chatId = ''}) {
    return ChatModel(
      chatId: chatId,
      LastMessage: data['LastMessage'],
      TimeSent: data['TimeSent'],
    );
  }
}
