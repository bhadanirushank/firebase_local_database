class UserModel {
  String? name;
  String? email;
  String? age;

  UserModel({this.age, this.name, this.email});

  Map<String, dynamic> toMap() {
    return {'name': name, 'email': email, 'age': age};
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(name: map['name'], age: map['age'], email: map['email']);
  }
}
