import 'package:flutter/material.dart';
import 'package:starshot/core/config/theme.dart';
import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:starshot/features/admin/presentation/admin_users_screen.dart';
import 'package:starshot/features/admin/presentation/admin_challenges_screen.dart';
import 'package:starshot/features/admin/presentation/admin_reports_screen.dart';
import 'package:starshot/features/admin/presentation/admin_moderation_screen.dart';
import 'package:starshot/features/admin/presentation/admin_badges_screen.dart';
import 'package:starshot/features/admin/presentation/admin_settings_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _index = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      AdminDashboardScreen(onNavigate: _setIndex),
      const AdminUsersScreen(),
      const AdminChallengesScreen(),
      const AdminReportsScreen(),
      const AdminModerationScreen(),
      const AdminBadgesScreen(),
      const AdminSettingsScreen(),
    ];
  }

  void _go(int i) {
    _setIndex(i);
    Navigator.pop(context);
  }

  void _setIndex(int i) {
    if (i == _index) return;
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin STARSHOT")),
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [StarshotTheme.primaryDark, StarshotTheme.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: StarshotTheme.primaryDark,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Panel Administrador",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              selected: _index == 0,
              onTap: () => _go(0),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text("Usuarios / Admins"),
              selected: _index == 1,
              onTap: () => _go(1),
            ),
            ListTile(
              leading: const Icon(Icons.flag),
              title: const Text("Desafios"),
              selected: _index == 2,
              onTap: () => _go(2),
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text("Reportes"),
              selected: _index == 3,
              onTap: () => _go(3),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.shield),
              title: const Text("Moderacion"),
              selected: _index == 4,
              onTap: () => _go(4),
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events),
              title: const Text("Insignias"),
              selected: _index == 5,
              onTap: () => _go(5),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Configuracion"),
              selected: _index == 6,
              onTap: () => _go(6),
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Cerrar sesion"),
              onTap: () async {
                final navigator = Navigator.of(context);
                navigator.pop();
                await SessionManager().clearSession();

                if (!mounted) return;

                navigator.pushNamedAndRemoveUntil(
                  "/login",
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
      body: _pages[_index],
    );
  }
}

