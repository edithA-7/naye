import 'package:starshot/data/db/app_database.dart';

class AdminStats {
  final int users;
  final int admins;
  final int challenges;
  final int photos;
  final int comments;

  AdminStats({
    required this.users,
    required this.admins,
    required this.challenges,
    required this.photos,
    required this.comments,
  });
}

class AdminStatsDao {
  Future<AdminStats> getStats() async {
    final db = await AppDatabase.instance.database;

    // ✅ CORRECCIÓN: Quitamos el guion bajo. De '_count' pasa a 'count'.
    Future<int> count(String sql) async {
      final res = await db.rawQuery(sql);
      return (res.first['total'] ?? 0) as int;
    }

    // Usamos la función corregida 'count'
    final users = await count(
      "SELECT COUNT(*) as total FROM users WHERE rol='user'",
    );
    final admins = await count(
      "SELECT COUNT(*) as total FROM users WHERE rol='admin'",
    );
    final challenges = await count("SELECT COUNT(*) as total FROM challenges");
    final photos = await count("SELECT COUNT(*) as total FROM photos");
    final comments = await count("SELECT COUNT(*) as total FROM comments");

    return AdminStats(
      users: users,
      admins: admins,
      challenges: challenges,
      photos: photos,
      comments: comments,
    );
  }
}

