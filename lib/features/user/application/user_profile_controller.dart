import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/db/user_dao.dart';
import 'package:starshot/data/models/user.dart';

class UserProfileData {
  final UserModel? user;
  final int totalPhotos;
  final int totalLikes;
  final int totalBadges;
  final List<String> lastPhotosPaths;

  const UserProfileData({
    required this.user,
    required this.totalPhotos,
    required this.totalLikes,
    required this.totalBadges,
    required this.lastPhotosPaths,
  });
}

class UserProfileController {
  final UserDao _userDao;

  UserProfileController({UserDao? userDao}) : _userDao = userDao ?? UserDao();

  Future<UserProfileData> loadProfile(int userId) async {
    final db = await AppDatabase.instance.database;
    final user = await _userDao.getUserById(userId);

    final photosCountRes = await db.rawQuery(
      "SELECT COUNT(*) as total FROM photos WHERE user_id = ?",
      [userId],
    );
    final likesRes = await db.rawQuery(
      "SELECT SUM(votos) as total FROM photos WHERE user_id = ?",
      [userId],
    );
    final badgeRes = await db.rawQuery(
      "SELECT COUNT(*) as total FROM user_badges WHERE user_id = ?",
      [userId],
    );
    final lastPhotosRes = await db.rawQuery(
      """
      SELECT ruta_imagen
      FROM photos
      WHERE user_id = ?
      ORDER BY fecha_envio DESC
      LIMIT 4
      """,
      [userId],
    );

    final totalPhotos = (photosCountRes.first["total"] ?? 0) as int;
    final rawLikes = likesRes.first["total"];
    final totalLikes = rawLikes == null ? 0 : rawLikes as int;
    final totalBadges = (badgeRes.first["total"] ?? 0) as int;

    final lastPaths = lastPhotosRes
        .map((row) => row["ruta_imagen"] as String)
        .toList();

    return UserProfileData(
      user: user,
      totalPhotos: totalPhotos,
      totalLikes: totalLikes,
      totalBadges: totalBadges,
      lastPhotosPaths: lastPaths,
    );
  }

  Future<void> updateUser(UserModel user) {
    return _userDao.updateUser(user);
  }
}
