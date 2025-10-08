class StatusModel {
  String id;
  String CanSee;
  String Caption;
  int TimeStamp;
  String Type;
  String Value;
  List Views;
  StatusModel({
    required this.id,
    required this.CanSee,
    required this.Caption,
    required this.TimeStamp,
    required this.Type,
    required this.Value,
    required this.Views,
  });
  factory StatusModel.fromJson(Map data, {String id = ''}) {
    return StatusModel(
      id: id,
      CanSee: data['CanSee'],
      Caption: data['Caption'],
      TimeStamp: data['TimeStamp'],
      Type: data['Type'],
      Value: data['Value'],
      Views: data['Views'],
    );
  }
}
