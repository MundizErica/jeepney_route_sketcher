import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/state_views.dart';
import '../../routes/view/route_card.dart';
import '../../routes/view_model/route_filter_view_model.dart';
import '../../routes/view_model/route_providers.dart';
import '../../auth/view_model/auth_providers.dart';
import '../view_model/saved_providers.dart';
import 'save_route_button.dart';

/// Screen 17: the routes you saved with the heart.
class SavedRoutesScreen extends ConsumerWidget {
  const SavedRoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesStreamProvider);
    final savedIds = ref.watch(savedIdsProvider).valueOrNull ?? <String>{};
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved routes')),
      body: SafeArea(
        child: routes.when(
          loading: () => const LoadingSkeleton(count: 3),
          error: (_, __) => ErrorState(
            offline: true,
            onRetry: () => ref.invalidate(routesStreamProvider),
          ),
          data: (all) {
            final list = applyRouteFilter(
              all,
              RouteFilter.saved,
              userId: user?.uid,
              savedIds: savedIds,
            );
            if (list.isEmpty) {
              return EmptyState(
                icon: Icons.favorite_border,
                title: 'No saved routes yet',
                message: 'Tap the heart on a route to save it here.',
                actionLabel: 'Find a route',
                onAction: () => context.go('/search'),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final route = list[i];
                return RouteCard(
                  route: route,
                  onTap: () => context.push('/route-detail', extra: route),
                  trailing: SaveRouteButton(routeId: route.id),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
