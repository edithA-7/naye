import 'package:sqflite/sqflite.dart';
import 'app_database.dart';
import '../models/challenge.dart';

class ChallengeDao {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<List<Challenge>> getAllChallenges() async {
    final db = await _db;
    final res = await db.query("challenges", orderBy: "fecha_inicio DESC");
    return res.map((e) => Challenge.fromMap(e)).toList();
  }

  Future<int> insertChallenge(Challenge c) async {
    final db = await _db;
    return db.insert("challenges", c.toMap());
  }

  Future<int> updateChallenge(Challenge c) async {
    final db = await _db;
    return db.update(
      "challenges",
      c.toMap(),
      where: "id = ?",
      whereArgs: [c.id],
    );
  }

  Future<int> deleteChallenge(int id) async {
    final db = await _db;
    return db.delete("challenges", where: "id = ?", whereArgs: [id]);
  }
}
