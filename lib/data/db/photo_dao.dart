import 'package:sqflite/sqflite.dart';
import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/models/photo.dart';

class PhotoDao {
  // Insertar foto
  Future<int> insertPhoto(Photo photo) async {
    final db = await AppDatabase.instance.database;
    return await db.insert(
      "photos",
      photo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Obtener fotos por challenge (ordenadas por votos descendente = ranking)
  Future<List<Photo>> getPhotosByChallenge(int challengeId) async {
    final db = await AppDatabase.instance.database;

    final result = await db.query(
      "photos",
      where: "challenge_id = ?",
      whereArgs: [challengeId],
      orderBy: "votos DESC, fecha_envio ASC",
    );

    return result.map((e) => Photo.fromMap(e)).toList();
  }

  // Actualizar foto (para votos, o cambios en general)
  Future<int> updatePhoto(Photo photo) async {
    final db = await AppDatabase.instance.database;

    return await db.update(
      "photos",
      photo.toMap(),
      where: "id = ?",
      whereArgs: [photo.id],
    );
  }

  // Conteo por usuario y desafio (limite de subida)
  Future<int> countUserPhotosForChallenge(int userId, int challengeId) async {
    final db = await AppDatabase.instance.database;
    final res = await db.rawQuery(
      "SELECT COUNT(*) as total FROM photos WHERE user_id = ? AND challenge_id = ?",
      [userId, challengeId],
    );
    return (res.first["total"] ?? 0) as int;
  }

  // Borrar foto (para moderacion admin)
  Future<int> deletePhoto(int id) async {
    final db = await AppDatabase.instance.database;
    return await db.delete(
      "photos",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}

