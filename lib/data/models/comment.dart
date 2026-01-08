class CommentModel {
  int? id;
  int photoId;
  int userId;
  String texto;
  String fecha;

  CommentModel({
    this.id,
    required this.photoId,
    required this.userId,
    required this.texto,
    required this.fecha,
  });

  Map<String, dynamic> toMap() => {
        "id": id,
        "photo_id": photoId,
        "user_id": userId,
        "texto": texto,
        "fecha": fecha,
      };

  factory CommentModel.fromMap(Map<String, dynamic> map) => CommentModel(
        id: map["id"] as int?,
        photoId: map["photo_id"] as int,
        userId: map["user_id"] as int,
        texto: map["texto"] as String,
        fecha: map["fecha"] as String,
      );
}
