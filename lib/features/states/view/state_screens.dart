import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/state_views.dart';

/// Screens 29 to 32. These are the "special states" every list uses. The real
/// screens show them by themselves; these pages let you see each one alone.
enum StateKind { emptyRoutes, emptyResults, loading, offline }

class StateScreen extends StatelessWidget {
  const StateScreen({super.key, required this.kind});

  final StateKind kind;

  @override
  Widget build(BuildContext context) {
    final title = switch (kind) {
      StateKind.emptyRoutes => 'No routes yet',
      StateKind.emptyResults => 'No results',
      StateKind.loading => 'Loading',
      StateKind.offline => 'No internet',
    };
    final Widget body = switch (kind) {
      StateKind.emptyRoutes => EmptyState(
          icon: Icons.route,
          title: 'No routes yet',
          message: 'Tap "Add route" to draw the first one.',
          actionLabel: 'Add route',
          onAction: () => context.push('/draw'),
        ),
      StateKind.emptyResults => EmptyState(
          icon: Icons.search_off,
          title: 'No routes found',
          message: 'Try different words, or add the route yourself.',
          actionLabel: 'Add a route',
          onAction: () => context.push('/draw'),
        ),
      StateKind.loading => const LoadingSkeleton(),
      StateKind.offline => ErrorState(
          offline: true,
          onRetry: () => context.pop(),
        ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: body),
    );
  }
}
