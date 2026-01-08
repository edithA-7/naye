import 'package:starshot/data/db/app_database.dart';

class AdminReportsData {
  final List<Map<String, dynamic>> challengeStats;
  final List<Map<String, dynamic>> topUsers;

  const AdminReportsData({
    required this.challengeStats,
    required this.topUsers,
  });
}

class AdminReportsController {
  Future<AdminReportsData> loadReports() async {
    final db = await AppDatabase.instance.database;

    final challengesRes = await db.rawQuery("""
      SELECT 
        c.id,
        c.titulo,
        COUNT(p.id) AS total_fotos,
        COALESCE(SUM(p.votos), 0) AS total_votos
      FROM challenges c
      LEFT JOIN photos p ON p.challenge_id = c.id
      GROUP BY c.id, c.titulo
      ORDER BY c.fecha_inicio DESC;
    """);

    final usersRes = await db.rawQuery("""
      SELECT 
        u.id,
        u.nombre,
        u.email,
        COUNT(p.id) AS total_fotos,
        COALESCE(SUM(p.votos), 0) AS total_likes
      FROM users u
      LEFT JOIN photos p ON p.user_id = u.id
      GROUP BY u.id, u.nombre, u.email
      ORDER BY total_likes DESC
      LIMIT 5;
    """);

    return AdminReportsData(
      challengeStats: challengesRes,
      topUsers: usersRes,
    );
  }
}
