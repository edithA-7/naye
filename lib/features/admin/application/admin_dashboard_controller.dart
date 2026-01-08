import 'package:starshot/data/db/app_database.dart';

class AdminDashboardSnapshot {
  final int totalUsers;
  final int totalAdmins;
  final int totalChallenges;
  final int activeChallenges;
  final int totalPhotos;
  final int totalVotes;
  final List<Map<String, dynamic>> challenges;
  final int? selectedChallengeId;
  final List<Map<String, dynamic>> topPhotos;
  final List<Map<String, dynamic>> lastUsers;

  const AdminDashboardSnapshot({
    required this.totalUsers,
    required this.totalAdmins,
    required this.totalChallenges,
    required this.activeChallenges,
    required this.totalPhotos,
    required this.totalVotes,
    required this.challenges,
    required this.selectedChallengeId,
    required this.topPhotos,
    required this.lastUsers,
  });
}

class AdminDashboardController {
  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  Future<AdminDashboardSnapshot> load({int? selectedChallengeId}) async {
    final db = await AppDatabase.instance.database;

    final usersRes = await db.rawQuery("SELECT COUNT(*) as total FROM users");
    final adminsRes = await db.rawQuery(
      "SELECT COUNT(*) as total FROM users WHERE rol = ?",
      ["admin"],
    );
    final challengesRes =
        await db.rawQuery("SELECT COUNT(*) as total FROM challenges");

    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final activeRes = await db.rawQuery(
      """
      SELECT COUNT(*) as total
      FROM challenges
      WHERE fecha_inicio <= ? AND fecha_fin >= ?
      """,
      [endOfDay.toIso8601String(), startOfDay.toIso8601String()],
    );

    final photosRes = await db.rawQuery("SELECT COUNT(*) as total FROM photos");
    final votesRes =
        await db.rawQuery("SELECT SUM(votos) as total FROM photos");

    final challengesList = await db.rawQuery(
      "SELECT id, titulo FROM challenges ORDER BY fecha_inicio DESC",
    );

    var resolvedId = selectedChallengeId;
    if (resolvedId != null) {
      final exists = challengesList.any((c) => c["id"] == resolvedId);
      if (!exists) resolvedId = null;
    }
    if (resolvedId == null && challengesList.isNotEmpty) {
      resolvedId = challengesList.first["id"] as int;
    }

    final topPhotos = await loadTopPhotos(resolvedId);

    final lastUsersRes = await db.rawQuery("""
      SELECT nombre, email, rol, fecha_registro
      FROM users
      ORDER BY fecha_registro DESC
      LIMIT 8
    """);

    return AdminDashboardSnapshot(
      totalUsers: _asInt(usersRes.first["total"]),
      totalAdmins: _asInt(adminsRes.first["total"]),
      totalChallenges: _asInt(challengesRes.first["total"]),
      activeChallenges: _asInt(activeRes.first["total"]),
      totalPhotos: _asInt(photosRes.first["total"]),
      totalVotes: _asInt(votesRes.first["total"]),
      challenges: challengesList,
      selectedChallengeId: resolvedId,
      topPhotos: topPhotos,
      lastUsers: lastUsersRes,
    );
  }

  Future<List<Map<String, dynamic>>> loadTopPhotos(int? challengeId) async {
    if (challengeId == null) return [];

    final db = await AppDatabase.instance.database;
    return db.rawQuery(
      """
      SELECT id, ruta_imagen, votos
      FROM photos
      WHERE challenge_id = ?
      ORDER BY votos DESC
      LIMIT 3
      """,
      [challengeId],
    );
  }
}
