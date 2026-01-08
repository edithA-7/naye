import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/models/comment.dart';

class CommentDao {
  Future<int> insertComment(CommentModel c) async {
    final db = await AppDatabase.instance.database;
    return db.insert("comments", c.toMap());
  }

  Future<List<CommentModel>> getCommentsByPhoto(int photoId) async {
    final db = await AppDatabase.instance.database;
    final res = await db.query(
      "comments",
      where: "photo_id = ?",
      whereArgs: [photoId],
      orderBy: "fecha DESC",
    );
    return res.map((e) => CommentModel.fromMap(e)).toList();
  }

  Future<int> deleteComment(int id) async {
    final db = await AppDatabase.instance.database;
    return db.delete("comments", where: "id = ?", whereArgs: [id]);
  }
}

