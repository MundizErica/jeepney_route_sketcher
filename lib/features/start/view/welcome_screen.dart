import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';

/// Screen 02: tells new users what the app does.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.yellow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.directions_bus,
                size: 40,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Draw it. Share it. Ride it.',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const Text(
              'A community guide to jeepney routes. Riders draw the routes, '
              'add the fare, and help keep them up to date.',
              style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 32),
            const _Feature(
              icon: Icons.draw,
              title: 'Draw routes',
              text: 'Tap the map to draw the path of a jeepney route.',
            ),
            const _Feature(
              icon: Icons.payments_outlined,
              title: 'Know the fare',
              text: 'See the fare and the 20% discount for students and seniors.',
            ),
            const _Feature(
              icon: Icons.search,
              title: 'Find your ride',
              text: 'Search by where you are going and filter by vehicle type.',
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => context.go('/sign-up'),
              child: const Text('Create an account'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => context.go('/log-in'),
              child: const Text('Log in'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Developer screen list'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2DED2)),
            ),
            child: Icon(icon, color: AppColors.blue),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(color: AppColors.muted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
