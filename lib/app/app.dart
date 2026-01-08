import 'package:flutter/material.dart';
import 'package:starshot/app/routing/app_routes.dart';
import 'package:starshot/core/config/theme.dart';

class StarshotApp extends StatelessWidget {
  const StarshotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STARSHOT',
      debugShowCheckedModeBanner: false,
      theme: StarshotTheme.build(),
      initialRoute: '/splash',
      routes: appRoutes,
    );
  }
}
