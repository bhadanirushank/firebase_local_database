class PostModel {
  String? title;
  String? body;
  String? photo;

  PostModel({this.title, this.body,this.photo});

  Map<String, dynamic> toMap() {
    return {'title': title, 'body': body,'photo':photo};
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(title: map['title'], body: map['body'],photo: map['photo']);
  }
}
