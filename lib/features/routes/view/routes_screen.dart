import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/widgets/app_bottom_bar.dart';
import '../../../core/widgets/firebase_warning.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../saved/view/save_route_button.dart';
import '../../saved/view_model/saved_providers.dart';
import '../view_model/route_filter_view_model.dart';
import '../view_model/route_providers.dart';
import 'delete_route_dialog.dart';
import 'route_card.dart';

/// Screen 11: the list of routes. It shows the READ part of CRUD and has the
/// buttons for Create (Add route), Update (Edit) and Delete.
class RoutesScreen extends ConsumerWidget {
  const RoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesStreamProvider);
    final firebaseError = ref.watch(firebaseErrorProvider);
    final user = ref.watch(currentUserProvider);
    final filter = ref.watch(routeFilterProvider);
    final savedIds = ref.watch(savedIdsProvider).valueOrNull ?? <String>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Routes')),
      bottomNavigationBar: const AppBottomBar(current: 1),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/draw'),
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.ink,
        icon: const Icon(Icons.add),
        label: const Text('Add route'),
      ),
      body: Column(
        children: [
          if (firebaseError != null) FirebaseWarning(message: firebaseError),
          _FilterChips(selected: filter),
          Expanded(
            child: routes.when(
              loading: () => const LoadingSkeleton(),
              error: (error, _) => ErrorState(
                message: error is RouteRepositoryException
                    ? error.message
                    : 'Could not load the routes. Please try again.',
                onRetry: () => ref.invalidate(routesStreamProvider),
              ),
              data: (all) {
                final list = applyRouteFilter(
                  all,
                  filter,
                  userId: user?.uid,
                  savedIds: savedIds,
                );
                if (list.isEmpty) return _EmptyView(filter: filter);
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final route = list[index];
                    // Only the person who added a route can edit or delete it.
                    final isOwner = user != null && route.authorId == user.uid;
                    return RouteCard(
                      route: route,
                      // Tap a card to see the details of the route.
                      onTap: () => context.push('/route-detail', extra: route),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SaveRouteButton(routeId: route.id),
                          if (isOwner)
                            PopupMenuButton<String>(
                              tooltip: 'More actions',
                              onSelected: (value) {
                                if (value == 'edit') {
                                  context.push('/route-form', extra: route);
                                } else {
                                  confirmAndDeleteRoute(context, ref, route);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            )
                          else
                            const Icon(Icons.chevron_right),
                          const SizedBox(width: 4),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips({required this.selected});

  final RouteFilter selected;

  static const _labels = {
    RouteFilter.all: 'All',
    RouteFilter.mine: 'My routes',
    RouteFilter.saved: 'Saved',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
      child: Wrap(
        spacing: 8,
        children: [
          for (final filter in RouteFilter.values)
            ChoiceChip(
              label: Text(_labels[filter]!),
              selected: selected == filter,
              onSelected: (_) =>
                  ref.read(routeFilterProvider.notifier).select(filter),
            ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.filter});

  final RouteFilter filter;

  @override
  Widget build(BuildContext context) {
    final String title;
    final String message;
    switch (filter) {
      case RouteFilter.all:
        title = 'No routes yet';
        message = 'Tap "Add route" to draw the first one.';
      case RouteFilter.mine:
        title = 'You have not added a route yet';
        message = 'Tap "Add route" to draw your first one.';
      case RouteFilter.saved:
        title = 'No saved routes yet';
        message = 'Tap the heart on a route to save it here.';
    }
    return EmptyState(
      icon: filter == RouteFilter.saved ? Icons.favorite_border : Icons.route,
      title: title,
      message: message,
    );
  }
}
