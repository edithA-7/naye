import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/db/comment_dao.dart';
import 'package:starshot/data/models/comment.dart';

class AdminModerationController {
  final CommentDao _commentDao;

  AdminModerationController({CommentDao? commentDao})
      : _commentDao = commentDao ?? CommentDao();

  Future<List<Map<String, dynamic>>> loadPhotos() async {
    final db = await AppDatabase.instance.database;
    return db.rawQuery("""
      SELECT
        p.id,
        p.ruta_imagen,
        p.votos,
        p.fecha_envio,
        p.user_id,
        p.challenge_id,
        u.nombre AS user_nombre,
        u.email AS user_email,
        c.titulo AS challenge_titulo
      FROM photos p
      LEFT JOIN users u ON u.id = p.user_id
      LEFT JOIN challenges c ON c.id = p.challenge_id
      ORDER BY p.fecha_envio DESC
    """);
  }

  Future<List<Map<String, dynamic>>> loadComments() async {
    final db = await AppDatabase.instance.database;
    return db.rawQuery("""
      SELECT
        cm.id,
        cm.texto,
        cm.fecha,
        cm.photo_id,
        cm.user_id,
        u.nombre AS user_nombre,
        u.email AS user_email
      FROM comments cm
      LEFT JOIN users u ON u.id = cm.user_id
      ORDER BY cm.fecha DESC
    """);
  }

  Future<void> deletePhoto(int photoId) async {
    final db = await AppDatabase.instance.database;
    await db.delete("comments", where: "photo_id = ?", whereArgs: [photoId]);
    await db.delete("photo_votes", where: "photo_id = ?", whereArgs: [photoId]);
    await db.delete("photos", where: "id = ?", whereArgs: [photoId]);
  }

  Future<void> deleteComment(int commentId) async {
    final db = await AppDatabase.instance.database;
    await db.delete("comments", where: "id = ?", whereArgs: [commentId]);
  }

  Future<List<Map<String, dynamic>>> loadPhotoComments(int photoId) async {
    final db = await AppDatabase.instance.database;
    return db.rawQuery(
      """
      SELECT
        cm.id,
        cm.texto,
        cm.fecha,
        cm.user_id,
        u.nombre AS user_nombre,
        u.email AS user_email
      FROM comments cm
      LEFT JOIN users u ON u.id = cm.user_id
      WHERE cm.photo_id = ?
      ORDER BY cm.fecha DESC
      """,
      [photoId],
    );
  }

  Future<void> addComment({
    required int photoId,
    required int userId,
    required String text,
  }) async {
    await _commentDao.insertComment(
      CommentModel(
        photoId: photoId,
        userId: userId,
        texto: text,
        fecha: DateTime.now().toIso8601String(),
      ),
    );
  }
}
