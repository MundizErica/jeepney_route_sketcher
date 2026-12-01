import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/widgets/app_bottom_bar.dart';
import '../../../core/widgets/firebase_warning.dart';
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
          Expanded(
            child: routes.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _ErrorView(
                message: error is RouteRepositoryException
                    ? error.message
                    : 'Could not load the routes. Please try again.',
                onRetry: () => ref.invalidate(routesStreamProvider),
              ),
              data: (list) => list.isEmpty
                  ? const _EmptyView()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final route = list[index];
                        return RouteCard(
                          route: route,
                          // Tap a card to see the details of the route.
                          onTap: () =>
                              context.push('/route-detail', extra: route),
                          trailing: PopupMenuButton<String>(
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
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.route, size: 56, color: AppColors.muted),
            const SizedBox(height: 16),
            Text(
              'No routes yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap "Add route" to draw the first one.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: AppColors.red),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
