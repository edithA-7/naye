import 'package:flutter/material.dart';
import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/features/user/presentation/user_challenges_screen.dart';
import 'package:starshot/features/user/presentation/user_feed_screen.dart';
import 'package:starshot/features/user/presentation/user_gallery_screen.dart';
import 'package:starshot/features/user/presentation/user_profile_screen.dart';

class AppDrawer extends StatelessWidget {
  final int userId;

  const AppDrawer({
    super.key,
    required this.userId,
  });

  void _replaceWith(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    navigator.pop();

    await SessionManager().clearSession();
    navigator.pushNamedAndRemoveUntil('/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text(
                "STARSHOT",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("Menu"),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.flag),
              title: const Text("Inicio / Desafios"),
              onTap: () => _replaceWith(
                context,
                UserChallengesScreen(userId: userId),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dynamic_feed),
              title: const Text("Feed general"),
              onTap: () => _replaceWith(
                context,
                UserFeedScreen(userId: userId),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Mi galeria"),
              onTap: () => _replaceWith(
                context,
                UserGalleryScreen(userId: userId),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Mi perfil"),
              onTap: () => _replaceWith(
                context,
                UserProfileScreen(userId: userId),
              ),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Cerrar sesion"),
              onTap: () => _logout(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

