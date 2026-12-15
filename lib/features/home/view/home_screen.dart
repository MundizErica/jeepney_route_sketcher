import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_bottom_bar.dart';
import '../../../core/widgets/firebase_warning.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../auth/view_model/auth_view_model.dart';
import '../../review/view_model/review_providers.dart';
import '../../routes/model/route_model.dart';
import '../../routes/view/route_card.dart';
import '../../routes/view_model/route_providers.dart';

/// Screen 10: the dashboard. A quick search, a summary of the community's
/// routes, and the latest routes.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesStreamProvider);
    final firebaseError = ref.watch(firebaseErrorProvider);
    final user = ref.watch(currentUserProvider);
    final openNotes = ref.watch(openInboxCountProvider);

    return Scaffold(
      bottomNavigationBar: const AppBottomBar(current: 0),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/draw'),
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.ink,
        icon: const Icon(Icons.add),
        label: const Text('Add route'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (firebaseError != null) FirebaseWarning(message: firebaseError),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Hi, ${user?.shownName ?? 'rider'}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Notifications',
                        onPressed: () => context.push('/notifications'),
                        icon: Badge(
                          isLabelVisible: openNotes > 0,
                          label: Text('$openNotes'),
                          child: const Icon(Icons.notifications_none),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Log out',
                        onPressed: () =>
                            ref.read(authViewModelProvider.notifier).logOut(),
                        icon: const Icon(Icons.logout),
                      ),
                    ],
                  ),
                  Text(
                    'Where to today?',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Find a jeepney route or add one you know.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 20),
                  _SearchBox(onTap: () => context.go('/search')),
                  const SizedBox(height: 24),
                  routes.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Could not load the routes. Check your connection.',
                        style: TextStyle(color: AppColors.red),
                      ),
                    ),
                    data: (list) => _Content(routes: list),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2DED2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(Icons.search, color: AppColors.muted),
              SizedBox(width: 12),
              Text(
                'Search origin and destination',
                style: TextStyle(color: AppColors.muted, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.routes});

  final List<RouteModel> routes;

  @override
  Widget build(BuildContext context) {
    final areaCount = routes.map((r) => r.area).toSet().length;
    final latest = routes.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                value: '${routes.length}',
                label: routes.length == 1 ? 'route shared' : 'routes shared',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Stat(
                value: '$areaCount',
                label: areaCount == 1 ? 'area covered' : 'areas covered',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Latest routes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/routes'),
              child: const Text('See all'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (latest.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No routes yet. Tap "Add route" to draw the first one.',
              style: TextStyle(color: AppColors.muted),
            ),
          )
        else
          for (final route in latest) ...[
            RouteCard(
              route: route,
              onTap: () => context.push('/route-detail', extra: route),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DED2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.blue,
            ),
          ),
          Text(label, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}
