import 'package:starshot/data/db/app_database.dart';

class UserFeedController {
  Future<List<Map<String, dynamic>>> loadFeed() async {
    final db = await AppDatabase.instance.database;
    return db.rawQuery("""
      SELECT
        p.id,
        p.user_id,
        p.challenge_id,
        p.ruta_imagen,
        p.votos,
        p.fecha_envio,
        u.nombre AS user_nombre,
        c.titulo AS challenge_titulo,
        c.descripcion AS challenge_desc,
        c.fecha_inicio AS challenge_inicio,
        c.fecha_fin AS challenge_fin,
        c.imagen_portada AS challenge_portada
      FROM photos p
      LEFT JOIN users u ON u.id = p.user_id
      LEFT JOIN challenges c ON c.id = p.challenge_id
      ORDER BY p.fecha_envio DESC
      LIMIT 100
    """);
  }
}
