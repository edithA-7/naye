class UserModel {
  final int? id;
  final String nombre;
  final String email;
  final String password;
  final String cedula;
  final String telefono;
  final String? avatarPath;
  final String rol;
  final String fechaRegistro;

  UserModel({
    this.id,
    required this.nombre,
    required this.email,
    required this.password,
    required this.cedula,
    required this.telefono,
    this.avatarPath,
    required this.rol,
    required this.fechaRegistro,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    int? parseInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    return UserModel(
      id: parseInt(map["id"]),
      nombre: (map["nombre"] ?? "").toString(),
      email: (map["email"] ?? "").toString(),
      password: (map["password"] ?? "").toString(),
      cedula: (map["cedula"] ?? "").toString(),
      telefono: (map["telefono"] ?? "").toString(),
      avatarPath: map["avatar_path"]?.toString(),
      rol: (map["rol"] ?? "").toString(),
      fechaRegistro: (map["fecha_registro"] ?? "").toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "nombre": nombre,
      "email": email,
      "password": password,
      "cedula": cedula,
      "telefono": telefono,
      "avatar_path": avatarPath,
      "rol": rol,
      "fecha_registro": fechaRegistro,
    };
  }
}
