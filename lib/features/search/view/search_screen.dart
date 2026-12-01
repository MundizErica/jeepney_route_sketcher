import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_bottom_bar.dart';
import '../../routes/model/route_model.dart';
import '../../routes/view/route_card.dart';
import '../../routes/view_model/route_providers.dart';
import '../view_model/search_view_model.dart';

/// Screen 15: "Where to?" Type where you are and where you are going, and the
/// matching routes show right below. Filter chips narrow it by vehicle type.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _from;
  late final TextEditingController _to;

  @override
  void initState() {
    super.initState();
    final filter = ref.read(searchProvider);
    _from = TextEditingController(text: filter.from);
    _to = TextEditingController(text: filter.to);
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(searchProvider);
    final viewModel = ref.read(searchProvider.notifier);
    final routes = ref.watch(routesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Where to?')),
      bottomNavigationBar: const AppBottomBar(current: 2),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          TextField(
            controller: _from,
            onChanged: viewModel.setFrom,
            decoration: const InputDecoration(
              labelText: 'From (place or area)',
              prefixIcon: Icon(Icons.trip_origin),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _to,
            onChanged: viewModel.setTo,
            decoration: const InputDecoration(
              labelText: 'To (place or area)',
              prefixIcon: Icon(Icons.place),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: filter.vehicleType == null,
                onSelected: (_) => viewModel.setVehicleType(null),
              ),
              for (final type in vehicleTypes)
                ChoiceChip(
                  label: Text(type),
                  selected: filter.vehicleType == type,
                  onSelected: (_) => viewModel.setVehicleType(type),
                ),
            ],
          ),
          const SizedBox(height: 20),
          routes.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => const Text(
              'Could not load the routes. Check your connection.',
              style: TextStyle(color: AppColors.red),
            ),
            data: (list) {
              final results = filterRoutes(
                list,
                from: filter.from,
                to: filter.to,
                vehicleType: filter.vehicleType,
              );
              if (results.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 48,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No routes found',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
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
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${results.length} ${results.length == 1 ? 'route' : 'routes'} found',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final route in results) ...[
                    RouteCard(
                      route: route,
                      onTap: () => context.push('/route-detail', extra: route),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
