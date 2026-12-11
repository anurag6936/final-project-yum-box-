import 'package:flutter/material.dart';

import '../app_info.dart';

/// About screen: who made this app (like the Name Card mini-project).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 70,
                backgroundColor: colors.primaryContainer,
                backgroundImage: const AssetImage(studentPhoto),
              ),
              const SizedBox(height: 16),
              Text(studentName, style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('Student ID: $studentId', style: textTheme.titleMedium),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(appName, style: textTheme.titleLarge),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Final project for Mobile App Design (Flutter), 2026-2.\n'
                'Recipe data from TheMealDB (themealdb.com).',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
