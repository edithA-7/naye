import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/data/db/user_dao.dart';
import 'package:starshot/data/models/user.dart';

class AdminSettingsController {
  final UserDao _userDao;
  final SessionManager _sessionManager;

  AdminSettingsController({
    UserDao? userDao,
    SessionManager? sessionManager,
  })  : _userDao = userDao ?? UserDao(),
        _sessionManager = sessionManager ?? SessionManager();

  Future<UserModel?> loadCurrentAdmin() async {
    final session = await _sessionManager.getSession();
    final id = session?.userId;
    if (id == null) return null;
    return _userDao.getUserById(id);
  }

  Future<UserModel> updatePassword(UserModel user, String newPassword) async {
    final updated = UserModel(
      id: user.id,
      nombre: user.nombre,
      email: user.email,
      password: newPassword,
      cedula: user.cedula,
      telefono: user.telefono,
      avatarPath: user.avatarPath,
      rol: user.rol,
      fechaRegistro: user.fechaRegistro,
    );

    await _userDao.updateUser(updated);
    return updated;
  }
}
