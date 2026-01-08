import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/db/photo_dao.dart';
import 'package:starshot/data/db/photo_vote_dao.dart';
import 'package:starshot/data/models/photo.dart';

class ChallengePost {
  final Photo photo;
  final String userName;

  const ChallengePost({
    required this.photo,
    required this.userName,
  });

  ChallengePost copyWith({Photo? photo}) {
    return ChallengePost(photo: photo ?? this.photo, userName: userName);
  }
}

class ChallengeDetailData {
  final List<ChallengePost> posts;
  final Set<int> votedPhotoIds;

  const ChallengeDetailData({
    required this.posts,
    required this.votedPhotoIds,
  });
}

class UserChallengeDetailController {
  final PhotoDao _photoDao;
  final PhotoVoteDao _photoVoteDao;

  UserChallengeDetailController({
    PhotoDao? photoDao,
    PhotoVoteDao? photoVoteDao,
  })  : _photoDao = photoDao ?? PhotoDao(),
        _photoVoteDao = photoVoteDao ?? PhotoVoteDao();

  Future<ChallengeDetailData> loadChallenge(int challengeId, int userId) async {
    final db = await AppDatabase.instance.database;
    final res = await db.rawQuery(
      """
      SELECT
        p.id,
        p.user_id,
        p.challenge_id,
        p.ruta_imagen,
        p.votos,
        p.fecha_envio,
        u.nombre AS user_nombre
      FROM photos p
      LEFT JOIN users u ON u.id = p.user_id
      WHERE p.challenge_id = ?
      ORDER BY p.fecha_envio DESC
      """,
      [challengeId],
    );

    final voted = await _photoVoteDao.getUserVotedPhotoIds(userId);

    final posts = res.map((row) {
      final photo = Photo(
        id: row["id"] as int?,
        challengeId: row["challenge_id"] as int,
        userId: row["user_id"] as int,
        rutaImagen: (row["ruta_imagen"] ?? "").toString(),
        votos: (row["votos"] ?? 0) as int,
        fechaEnvio: (row["fecha_envio"] ?? "").toString(),
      );
      final userName = (row["user_nombre"] ?? "Usuario").toString();
      return ChallengePost(photo: photo, userName: userName);
    }).toList();

    return ChallengeDetailData(posts: posts, votedPhotoIds: voted);
  }

  Future<int> countUserPhotosForChallenge(int userId, int challengeId) {
    return _photoDao.countUserPhotosForChallenge(userId, challengeId);
  }

  Future<void> addPhoto(Photo photo) {
    return _photoDao.insertPhoto(photo);
  }

  Future<void> updatePhoto(Photo photo) {
    return _photoDao.updatePhoto(photo);
  }

  Future<void> addVote(int userId, int photoId) {
    return _photoVoteDao.addVote(userId, photoId);
  }

  Future<void> removeVote(int userId, int photoId) {
    return _photoVoteDao.removeVote(userId, photoId);
  }
}
