import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_bottom_bar.dart';
import '../../routes/model/route_model.dart';
import '../view_model/search_view_model.dart';

/// Screen 15: "Where to?" Type where you are and where you are going, pick a
/// vehicle type, then tap Search routes to open the results (screen 16).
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

  void _swap() {
    final from = _from.text;
    _from.text = _to.text;
    _to.text = from;
    ref.read(searchProvider.notifier).swap();
  }

  void _search() => context.push('/results');

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(searchProvider);
    final viewModel = ref.read(searchProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Where to?')),
      bottomNavigationBar: const AppBottomBar(current: 2),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    TextField(
                      controller: _from,
                      onChanged: viewModel.setFrom,
                      textInputAction: TextInputAction.next,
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
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _search(),
                      decoration: const InputDecoration(
                        labelText: 'To (place or area)',
                        prefixIcon: Icon(Icons.place),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Swap From and To',
                onPressed: _swap,
                icon: const Icon(Icons.swap_vert),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Vehicle type',
            style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _search,
            icon: const Icon(Icons.search),
            label: const Text('Search routes'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Leave both boxes empty to see every route.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
