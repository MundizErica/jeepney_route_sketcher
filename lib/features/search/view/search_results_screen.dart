import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../routes/model/route_model.dart';
import '../../routes/view/route_card.dart';
import '../../routes/view_model/route_providers.dart';
import '../../saved/view/save_route_button.dart';
import '../view_model/search_view_model.dart';

/// Screen 16: the routes that match the search, best match first.
/// The rider can change the order, save a route with the heart, or open it.
class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});

  static const _sortLabels = {
    SearchSort.bestMatch: 'Best match',
    SearchSort.cheapest: 'Cheapest',
    SearchSort.shortest: 'Shortest',
    SearchSort.newest: 'Newest',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(searchProvider);
    final routes = ref.watch(routesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search results')),
      body: SafeArea(
        child: routes.when(
          loading: () => const LoadingSkeleton(),
          error: (error, _) => ErrorState(
            offline: true,
            onRetry: () => ref.invalidate(routesStreamProvider),
          ),
          data: (all) {
            final results = searchRoutes(all, filter);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              children: [
                _Summary(filter: filter),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final sort in SearchSort.values)
                      ChoiceChip(
                        label: Text(_sortLabels[sort]!),
                        selected: filter.sort == sort,
                        onSelected: (_) =>
                            ref.read(searchProvider.notifier).setSort(sort),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (results.isEmpty)
                  _NoResults(all: all, filter: filter)
                else ...[
                  Text(
                    '${results.length} ${results.length == 1 ? 'route' : 'routes'} found',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final route in results) ...[
                    _ResultCard(route: route),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// "Cubao → Quiapo · Modern" and a button to go back and change it.
class _Summary extends StatelessWidget {
  const _Summary({required this.filter});

  final SearchFilter filter;

  @override
  Widget build(BuildContext context) {
    final from = filter.from.trim();
    final to = filter.to.trim();
    final String title;
    if (from.isNotEmpty && to.isNotEmpty) {
      title = '$from → $to';
    } else if (from.isNotEmpty) {
      title = 'From $from';
    } else if (to.isNotEmpty) {
      title = 'To $to';
    } else {
      title = 'All routes';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DED2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  filter.vehicleType ?? 'All vehicle types',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/search'),
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.route});

  final RouteModel route;

  @override
  Widget build(BuildContext context) {
    return RouteCard(
      route: route,
      onTap: () => context.push('/route-detail', extra: route),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SaveRouteButton(routeId: route.id),
          const Icon(Icons.chevron_right),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// Shown when nothing matches. If the rider typed both places, the routes
/// that match only one of them are listed, in case a transfer is possible.
class _NoResults extends StatelessWidget {
  const _NoResults({required this.all, required this.filter});

  final List<RouteModel> all;
  final SearchFilter filter;

  @override
  Widget build(BuildContext context) {
    final partial = partialMatches(all, filter);
    return Column(
      children: [
        const SizedBox(height: 16),
        const Icon(Icons.search_off, size: 48, color: AppColors.muted),
        const SizedBox(height: 12),
        const Text(
          'No routes found',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Try different words, or add the route yourself.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => context.push('/draw'),
          child: const Text('Add a route'),
        ),
        if (partial.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'These routes match one of your places',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'You may be able to take one and change to another.',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          for (final route in partial) ...[
            _ResultCard(route: route),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}
