import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/models/badge.dart';

class BadgeDao {
  final table = "badges";

  Future<List<Badge>> getAllBadges() async {
    final db = await AppDatabase.instance.database;
    final res = await db.query(table, orderBy: "id DESC");
    return res.map((e) => Badge.fromMap(e)).toList();
  }

  Future<int> insertBadge(Badge b) async {
    final db = await AppDatabase.instance.database;
    return db.insert(table, b.toMap());
  }

  Future<int> updateBadge(Badge b) async {
    final db = await AppDatabase.instance.database;
    return db.update(table, b.toMap(), where: "id = ?", whereArgs: [b.id]);
  }

  Future<int> deleteBadge(int id) async {
    final db = await AppDatabase.instance.database;

    // Limpieza: quitar de usuarios primero
    await db.delete("user_badges", where: "badge_id = ?", whereArgs: [id]);

    return db.delete(table, where: "id = ?", whereArgs: [id]);
  }

  Future<List<Badge>> getUserBadges(int userId) async {
    final db = await AppDatabase.instance.database;

    final result = await db.rawQuery(
      """
      SELECT b.*
      FROM badges b
      JOIN user_badges ub ON ub.badge_id = b.id
      WHERE ub.user_id = ?
      ORDER BY ub.fecha_obtenida DESC
    """,
      [userId],
    );

    return result.map((e) => Badge.fromMap(e)).toList();
  }
}

