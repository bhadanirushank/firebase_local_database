class CommentModel {
  String? body;

  CommentModel({this.body});

  Map<String,dynamic>toMap(){
    return {'body':body};
  }
  factory CommentModel.fromMap(Map<String,dynamic>map){
    return CommentModel(body: map['body']);
  }
}