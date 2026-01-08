import 'package:starshot/core/session/user_role.dart';

class Session {
  final int userId;
  final UserRole role;

  const Session({
    required this.userId,
    required this.role,
  });
}
