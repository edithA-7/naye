import 'package:starshot/data/db/app_database.dart';

class DashboardDao {

  Future<int> countUsers() async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery("SELECT COUNT(*) as total FROM users");
    return result.first["total"] as int;
  }

  Future<int> countChallenges() async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery("SELECT COUNT(*) as total FROM challenges");
    return result.first["total"] as int;
  }

  Future<int> countPhotos() async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery("SELECT COUNT(*) as total FROM photos");
    return result.first["total"] as int;
  }

  Future<int> countTotalVotes() async {
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery("SELECT SUM(votos) as total FROM photos");
    final value = result.first["total"];
    return value == null ? 0 : value as int;
  }

  Future<List<Map<String, dynamic>>> topPhotos() async {
    final db = await AppDatabase.instance.database;
    return await db.rawQuery("""
      SELECT id, ruta_imagen, votos 
      FROM photos
      ORDER BY votos DESC
      LIMIT 3
    """);
  }

  Future<List<Map<String, dynamic>>> lastUsers() async {
    final db = await AppDatabase.instance.database;
    return await db.rawQuery("""
      SELECT nombre, email, fecha_registro
      FROM users
      ORDER BY fecha_registro DESC
      LIMIT 5
    """);
  }
}

