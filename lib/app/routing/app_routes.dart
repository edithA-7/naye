import 'package:flutter/material.dart';
import 'package:starshot/core/session/session_gate.dart';
import 'package:starshot/core/session/user_role.dart';
import 'package:starshot/features/admin/presentation/admin_badges_screen.dart';
import 'package:starshot/features/admin/presentation/admin_challenges_screen.dart';
import 'package:starshot/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:starshot/features/admin/presentation/admin_home_screen.dart';
import 'package:starshot/features/admin/presentation/admin_moderation_screen.dart';
import 'package:starshot/features/admin/presentation/admin_reports_screen.dart';
import 'package:starshot/features/admin/presentation/admin_settings_screen.dart';
import 'package:starshot/features/admin/presentation/admin_users_screen.dart';
import 'package:starshot/features/auth/presentation/login_screen.dart';
import 'package:starshot/features/auth/presentation/register_screen.dart';
import 'package:starshot/features/splash/presentation/splash_screen.dart';
import 'package:starshot/features/user/presentation/user_home_screen.dart';
import 'package:starshot/features/user/presentation/user_profile_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/splash': (_) => const SplashScreen(),

  '/': (_) => const LoginScreen(),
  '/register': (_) => const RegisterScreen(),
  '/login': (_) => const LoginScreen(),

  '/admin': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminHomeScreen(),
      ),
  '/admin/home': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminHomeScreen(),
      ),
  '/admin/dashboard': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => AdminDashboardScreen(onNavigate: (_) {}),
      ),
  '/admin/users': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminUsersScreen(),
      ),
  '/admin/challenges': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminChallengesScreen(),
      ),
  '/admin/reports': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminReportsScreen(),
      ),
  '/admin/moderation': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminModerationScreen(),
      ),
  '/admin/badges': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminBadgesScreen(),
      ),
  '/admin/settings': (_) => SessionGate(
        allowedRoles: const [UserRole.admin],
        fallback: const LoginScreen(),
        builder: (_) => const AdminSettingsScreen(),
      ),

  '/user/home': (_) => SessionGate(
        allowedRoles: const [UserRole.user],
        fallback: const LoginScreen(),
        builder: (session) => UserHomeScreen(userId: session.userId),
      ),
  '/user/profile': (_) => SessionGate(
        allowedRoles: const [UserRole.user],
        fallback: const LoginScreen(),
        builder: (session) => UserProfileScreen(userId: session.userId),
      ),
};
