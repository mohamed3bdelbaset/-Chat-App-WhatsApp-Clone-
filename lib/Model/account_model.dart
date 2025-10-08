class AccountModel {
  String? id;
  String name;
  String photo;
  String phone;
  String about;
  String email;
  List token;
  AccountModel({
    this.id,
    required this.name,
    required this.photo,
    required this.phone,
    required this.about,
    required this.email,
    required this.token,
  });
  factory AccountModel.fromJson(Map data, {String id = ''}) {
    return AccountModel(
      id: id,
      name: data['Name'],
      photo: data['PhotoUrl'],
      phone: data['phoneNumber'],
      about: data['About'],
      email: data['Email'],
      token: data['Tokens'],
    );
  }
  static Map<String, dynamic> toJson(AccountModel model) {
    return {
      "Name": model.name,
      "PhotoUrl": model.photo,
      "Email": model.email,
      "phoneNumber": model.phone,
      "About": model.about,
      "Tokens": model.token,
    };
  }
}
