import 'package:starshot/data/db/app_database.dart';

class UserBadgeDao {
  Future<bool> alreadyHas(int userId, int badgeId) async {
    final db = await AppDatabase.instance.database;
    final res = await db.query(
      "user_badges",
      where: "user_id = ? AND badge_id = ?",
      whereArgs: [userId, badgeId],
      limit: 1,
    );
    return res.isNotEmpty;
  }

  Future<int> assign(int userId, int badgeId) async {
    final db = await AppDatabase.instance.database;

    final exists = await alreadyHas(userId, badgeId);
    if (exists) return 0;

    return db.insert("user_badges", {
      "user_id": userId,
      "badge_id": badgeId,
      "fecha_obtenida": DateTime.now().toIso8601String(),
    });
  }

  Future<int> removeById(int userBadgeId) async {
    final db = await AppDatabase.instance.database;
    return db.delete("user_badges", where: "id = ?", whereArgs: [userBadgeId]);
  }

  Future<List<Map<String, dynamic>>> getUserBadgeRows(int userId) async {
    final db = await AppDatabase.instance.database;

    return db.rawQuery(
      """
      SELECT 
        ub.id as user_badge_id,
        ub.fecha_obtenida,
        b.id as badge_id,
        b.nombre,
        b.descripcion,
        b.icono
      FROM user_badges ub
      JOIN badges b ON b.id = ub.badge_id
      WHERE ub.user_id = ?
      ORDER BY ub.fecha_obtenida DESC
    """,
      [userId],
    );
  }
}

