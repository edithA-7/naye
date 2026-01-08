import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/db/badge_dao.dart';
import 'package:starshot/data/db/user_badge_dao.dart';
import 'package:starshot/data/models/badge.dart' as model;

class AdminBadgesController {
  final BadgeDao _badgeDao;
  final UserBadgeDao _userBadgeDao;

  AdminBadgesController({
    BadgeDao? badgeDao,
    UserBadgeDao? userBadgeDao,
  })  : _badgeDao = badgeDao ?? BadgeDao(),
        _userBadgeDao = userBadgeDao ?? UserBadgeDao();

  Future<List<model.Badge>> loadBadges() {
    return _badgeDao.getAllBadges();
  }

  Future<List<Map<String, dynamic>>> loadUsers() async {
    final db = await AppDatabase.instance.database;
    return db.rawQuery("""
      SELECT id, nombre, email, rol
      FROM users
      ORDER BY fecha_registro DESC
    """);
  }

  Future<List<Map<String, dynamic>>> loadAssigned(int userId) {
    return _userBadgeDao.getUserBadgeRows(userId);
  }

  Future<void> saveBadge(model.Badge badge) async {
    if (badge.id == null) {
      await _badgeDao.insertBadge(badge);
    } else {
      await _badgeDao.updateBadge(badge);
    }
  }

  Future<void> deleteBadge(int badgeId) {
    return _badgeDao.deleteBadge(badgeId);
  }

  Future<int> assignBadge(int userId, int badgeId) {
    return _userBadgeDao.assign(userId, badgeId);
  }

  Future<void> removeAssigned(int userBadgeId) {
    return _userBadgeDao.removeById(userBadgeId);
  }
}
