class GroupsModel {
  String groupId;
  String LastMessage;
  int TimeSent;
  String Image;
  String Name;

  GroupsModel({
    required this.groupId,
    required this.TimeSent,
    required this.LastMessage,
    required this.Image,
    required this.Name,
  });

  factory GroupsModel.fromJson(Map data, {String chatId = ''}) {
    return GroupsModel(
      groupId: chatId,
      LastMessage: data['LastMessage'],
      TimeSent: data['TimeSent'],
      Image: data['Image'],
      Name: data['Name'],
    );
  }
}
