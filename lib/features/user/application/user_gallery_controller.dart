import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/models/photo.dart';

class UserGalleryController {
  Future<List<Photo>> loadPhotos(int userId) async {
    final db = await AppDatabase.instance.database;
    final res = await db.query(
      "photos",
      where: "user_id = ?",
      whereArgs: [userId],
      orderBy: "fecha_envio DESC",
    );
    return res.map((e) => Photo.fromMap(e)).toList();
  }
}
