class Badge {
  final int? id;
  final String nombre;
  final String descripcion;
  final String icono;

  Badge({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.icono,
  });

  factory Badge.fromMap(Map<String, dynamic> map) {
    return Badge(
      id: map["id"],
      nombre: map["nombre"],
      descripcion: map["descripcion"],
      icono: map["icono"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "nombre": nombre,
      "descripcion": descripcion,
      "icono": icono,
    };
  }
}
