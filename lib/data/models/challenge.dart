class Challenge {
  final int? id;
  final String titulo;
  final String? descripcion;
  final String fechaInicio;
  final String fechaFin;
  final String? imagenPortada;

  Challenge({
    this.id,
    required this.titulo,
    this.descripcion,
    required this.fechaInicio,
    required this.fechaFin,
    this.imagenPortada,
  });

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map["id"],
      titulo: map["titulo"],
      descripcion: map["descripcion"],
      fechaInicio: map["fecha_inicio"],
      fechaFin: map["fecha_fin"],
      imagenPortada: map["imagen_portada"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "titulo": titulo,
      "descripcion": descripcion,
      "fecha_inicio": fechaInicio,
      "fecha_fin": fechaFin,
      "imagen_portada": imagenPortada,
    };
  }
}
