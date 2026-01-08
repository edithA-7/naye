import 'package:flutter/material.dart';

class BadgeWidget extends StatelessWidget {
  final String iconPath; // ruta en assets, ej: assets/badges/primer_paso.png
  final String label;

  const BadgeWidget({
    super.key,
    required this.iconPath,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: Colors.deepPurple.shade100,
          backgroundImage: AssetImage(iconPath),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
