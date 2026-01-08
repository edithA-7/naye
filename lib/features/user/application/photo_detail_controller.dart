import 'package:starshot/data/db/comment_dao.dart';
import 'package:starshot/data/db/photo_dao.dart';
import 'package:starshot/data/db/photo_vote_dao.dart';
import 'package:starshot/data/db/user_dao.dart';
import 'package:starshot/data/models/comment.dart';
import 'package:starshot/data/models/photo.dart';
import 'package:starshot/data/models/user.dart';

class PhotoDetailController {
  final CommentDao _commentDao;
  final UserDao _userDao;
  final PhotoDao _photoDao;
  final PhotoVoteDao _photoVoteDao;

  PhotoDetailController({
    CommentDao? commentDao,
    UserDao? userDao,
    PhotoDao? photoDao,
    PhotoVoteDao? photoVoteDao,
  })  : _commentDao = commentDao ?? CommentDao(),
        _userDao = userDao ?? UserDao(),
        _photoDao = photoDao ?? PhotoDao(),
        _photoVoteDao = photoVoteDao ?? PhotoVoteDao();

  Future<UserModel?> loadUser(int userId) {
    return _userDao.getUserById(userId);
  }

  Future<Set<int>> loadVotedPhotoIds(int userId) {
    return _photoVoteDao.getUserVotedPhotoIds(userId);
  }

  Future<List<CommentModel>> loadComments(int photoId) {
    return _commentDao.getCommentsByPhoto(photoId);
  }

  Future<void> addComment({
    required int photoId,
    required int userId,
    required String text,
  }) async {
    await _commentDao.insertComment(
      CommentModel(
        photoId: photoId,
        userId: userId,
        texto: text,
        fecha: DateTime.now().toIso8601String(),
      ),
    );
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
