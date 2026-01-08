import 'dart:async';
import 'package:flutter/material.dart';
import 'package:starshot/core/config/theme.dart';
import 'package:starshot/core/session/session_manager.dart';
import 'package:starshot/core/session/user_role.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);

    _controller.forward();

    Timer(const Duration(seconds: 2), () {
      _goNext();
    });
  }

  Future<void> _goNext() async {
    final session = await SessionManager().getSession();

    if (!mounted) return;

    if (session != null) {
      final route = session.role == UserRole.admin ? '/admin' : '/user/home';
      Navigator.of(context).pushReplacementNamed(route);
    } else {
      Navigator.of(context).pushReplacementNamed("/login");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              StarshotTheme.primaryDark,
              StarshotTheme.primary,
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 80,
              left: 40,
              child: Icon(
                Icons.star,
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
            Positioned(
              bottom: 120,
              right: 30,
              child: Icon(
                Icons.star,
                color: Colors.white.withValues(alpha: 0.4),
              ),
            ),
            Positioned(
              top: 200,
              right: 90,
              child: Icon(
                Icons.star,
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            Center(
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.star, size: 72, color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      "STARSHOT",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        letterSpacing: 4,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Photo Challenge App",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

