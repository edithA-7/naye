import 'package:flutter/material.dart';
import 'package:starshot/features/user/presentation/user_challenges_screen.dart';

class UserHomeScreen extends StatelessWidget {
  final int userId;

  const UserHomeScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    // Si en algún lugar aún te manda a UserHomeScreen,
    // igual verás la lista real de desafíos.
    return UserChallengesScreen(userId: userId);
  }
}

