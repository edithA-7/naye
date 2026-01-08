import 'package:starshot/data/db/user_dao.dart';
import 'package:starshot/data/models/user.dart';

class AuthService {
  final UserDao _userDao = UserDao();

  /// REGISTRAR USUARIO
  Future<int> register(UserModel user) async {
    // 1️⃣ Verificar si el correo ya existe
    final exists = await _userDao.getUserByEmail(user.email);
    if (exists != null) {
      throw Exception("EMAIL_EXISTS");
    }

    // 2️⃣ Insertar usuario
    final id = await _userDao.insertUser(user);

    return id; // 🔑 IMPORTANTE: devolver ID real
  }

  /// LOGIN
  Future<UserModel?> login(String email, String password) async {
    final user = await _userDao.getUserByEmail(email);

    if (user == null) return null;
    if (user.password != password) return null;

    return user;
  }
}

