import 'package:flutter/material.dart';
import 'package:starshot/core/session/session.dart';
import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/core/session/user_role.dart';

class SessionGate extends StatelessWidget {
  final List<UserRole> allowedRoles;
  final Widget Function(Session session) builder;
  final Widget fallback;

  const SessionGate({
    super.key,
    required this.allowedRoles,
    required this.builder,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Session?>(
      future: SessionManager().getSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = snapshot.data;
        if (session == null || !allowedRoles.contains(session.role)) {
          return fallback;
        }

        return builder(session);
      },
    );
  }
}
