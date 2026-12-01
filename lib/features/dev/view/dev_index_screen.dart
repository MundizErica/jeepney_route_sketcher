import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/screens.dart';
import '../../../app/theme.dart';

/// Developer view: lists all 32 screens so you can click through the app
/// from day one. Remove it (or hide it in debug mode only) before release.
class DevIndexScreen extends StatelessWidget {
  const DevIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<ScreenInfo>>{};
    for (final s in appScreens) {
      groups.putIfAbsent(s.group, () => []).add(s);
    }
    final builtCount = appScreens.where((s) => s.built).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Jeepney Route Sketcher')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text(
            'Screen list (developer view)',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            '$builtCount of ${appScreens.length} screens built. '
            'Tap a screen to open it.',
            style: const TextStyle(color: AppColors.muted),
          ),
          for (final entry in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 4),
              child: Text(
                entry.key,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            for (final s in entry.value)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.title),
                trailing: s.built
                    ? const Text(
                        'Built',
                        style: TextStyle(
                          color: AppColors.blue,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: () => context.push(s.path),
              ),
          ],
        ],
      ),
    );
  }
}
