import 'package:sqflite/sqflite.dart';
import 'package:starshot/data/db/app_database.dart';

class ModerationDao {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<List<Map<String, dynamic>>> getRecentPhotos() async {
    final db = await _db;

    return db.rawQuery("""
      SELECT
        p.id,
        p.ruta_imagen,
        p.votos,
        p.fecha_envio,
        c.titulo AS challenge_titulo,
        u.nombre AS user_nombre,
        (SELECT COUNT(*) FROM comments cm WHERE cm.photo_id = p.id) AS comments_total
      FROM photos p
      LEFT JOIN challenges c ON c.id = p.challenge_id
      LEFT JOIN users u ON u.id = p.user_id
      ORDER BY p.fecha_envio DESC
    """);
  }
  
  Future<List<Map<String, dynamic>>> getRecentComments() async {
    final db = await _db;

    return db.rawQuery("""
      SELECT
        cm.id,
        cm.texto,
        cm.fecha,
        u.nombre AS user_nombre,
        p.id AS photo_id,
        p.ruta_imagen AS photo_path,
        c.titulo AS challenge_titulo
      FROM comments cm
      LEFT JOIN users u ON u.id = cm.user_id
      LEFT JOIN photos p ON p.id = cm.photo_id
      LEFT JOIN challenges c ON c.id = p.challenge_id
      ORDER BY cm.fecha DESC
    """);
  }

  /// ✅ Borra foto + todo lo relacionado (votos y comentarios)
  Future<void> deletePhotoCascade(int photoId) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        "photo_votes",
        where: "photo_id = ?",
        whereArgs: [photoId],
      );
      await txn.delete("comments", where: "photo_id = ?", whereArgs: [photoId]);
      await txn.delete("photos", where: "id = ?", whereArgs: [photoId]);
    });
  }

  Future<void> deleteComment(int commentId) async {
    final db = await _db;
    await db.delete("comments", where: "id = ?", whereArgs: [commentId]);
  }
}

