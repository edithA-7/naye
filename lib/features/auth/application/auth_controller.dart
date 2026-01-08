import 'package:starshot/core/session/session.dart';
import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/core/session/user_role.dart';
import 'package:starshot/data/models/user.dart';
import 'package:starshot/features/auth/data/auth_service.dart';
import 'package:starshot/features/auth/data/email_service.dart';

class AuthController {
  final AuthService _authService;
  final SessionManager _sessionManager;

  AuthController({
    AuthService? authService,
    SessionManager? sessionManager,
  })  : _authService = authService ?? AuthService(),
        _sessionManager = sessionManager ?? SessionManager();

  Future<Session?> signIn(String email, String password) async {
    final user = await _authService.login(email, password);
    if (user == null || user.id == null) return null;

    final role = parseUserRole(user.rol);
    await _sessionManager.saveSession(userId: user.id!, role: role);
    return Session(userId: user.id!, role: role);
  }

  Future<int> register(UserModel user) {
    return _authService.register(user);
  }

  Future<void> sendWelcomeEmail(UserModel user) async {
    await EmailService.sendWelcomeEmail(
      toEmail: user.email,
      toName: user.nombre,
    );
  }
}
