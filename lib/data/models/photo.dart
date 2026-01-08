class Photo {
  int? id;
  int challengeId;
  int userId;
  String rutaImagen;
  int votos;
  String fechaEnvio;

  Photo({
    this.id,
    required this.challengeId,
    required this.userId,
    required this.rutaImagen,
    required this.votos,
    required this.fechaEnvio,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "challenge_id": challengeId,
      "user_id": userId,
      "ruta_imagen": rutaImagen,
      "votos": votos,
      "fecha_envio": fechaEnvio,
    };
  }

  factory Photo.fromMap(Map<String, dynamic> map) {
    return Photo(
      id: map["id"] as int?,
      challengeId: map["challenge_id"] as int,
      userId: map["user_id"] as int,
      rutaImagen: map["ruta_imagen"] as String,
      votos: (map["votos"] ?? 0) as int,
      fechaEnvio: map["fecha_envio"] as String,
    );
  }
}

