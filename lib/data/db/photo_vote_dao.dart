import 'package:sqflite/sqflite.dart';
import 'package:starshot/data/db/app_database.dart';

class PhotoVoteDao {
  Future<bool> hasUserVoted(int userId, int photoId) async {
    final db = await AppDatabase.instance.database;
    final res = await db.query(
      "photo_votes",
      where: "user_id = ? AND photo_id = ?",
      whereArgs: [userId, photoId],
      limit: 1,
    );
    return res.isNotEmpty;
  }

  Future<void> addVote(int userId, int photoId) async {
    final db = await AppDatabase.instance.database;
    await db.insert(
      "photo_votes",
      {
        "user_id": userId,
        "photo_id": photoId,
        "fecha": DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeVote(int userId, int photoId) async {
    final db = await AppDatabase.instance.database;
    await db.delete(
      "photo_votes",
      where: "user_id = ? AND photo_id = ?",
      whereArgs: [userId, photoId],
    );
  }

  Future<Set<int>> getUserVotedPhotoIds(int userId) async {
    final db = await AppDatabase.instance.database;
    final res = await db.query(
      "photo_votes",
      columns: ["photo_id"],
      where: "user_id = ?",
      whereArgs: [userId],
    );

    return res.map((e) => e["photo_id"] as int).toSet();
  }
}

