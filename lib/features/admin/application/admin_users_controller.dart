import 'package:starshot/data/db/user_dao.dart';
import 'package:starshot/data/models/user.dart';

class AdminUsersController {
  final UserDao _userDao;

  AdminUsersController({UserDao? userDao}) : _userDao = userDao ?? UserDao();

  Future<List<UserModel>> loadUsers() {
    return _userDao.getAllUsers();
  }

  Future<UserModel?> getUserByEmail(String email) {
    return _userDao.getUserByEmail(email);
  }

  Future<int> countAdmins() {
    return _userDao.countAdmins();
  }

  Future<int> saveUser(UserModel user) {
    if (user.id == null) return _userDao.insertUser(user);
    return _userDao.updateUser(user);
  }

  Future<int> deleteUser(int id) {
    return _userDao.deleteUser(id);
  }
}
