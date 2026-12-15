import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../app/theme.dart';
import '../../routes/model/route_model.dart';
import '../../routes/view_model/route_providers.dart';
import '../view_model/draw_view_model.dart';

/// Screen 13: tap the map to draw a route. This is the "View" in MVVM:
/// it only shows the ViewModel's state and sends taps back to it.
class DrawScreen extends ConsumerWidget {
  const DrawScreen({super.key});

  // Davao City.
  static const LatLng _center = LatLng(7.0731, 125.6128);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(drawViewModelProvider);
    final viewModel = ref.read(drawViewModelProvider.notifier);
    // Routes already saved in the database are drawn in gray for context.
    final saved = ref.watch(routesStreamProvider).valueOrNull ??
        const <RouteModel>[];

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 13,
                    onTap: (tapPosition, point) => viewModel.addPoint(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      // Change this to your real app id before release.
                      userAgentPackageName:
                          'com.example.jeepney_route_sketcher',
                    ),
                    PolylineLayer(
                      polylines: [
                        for (final route in saved)
                          Polyline(
                            points: route.path,
                            strokeWidth: 4,
                            color: AppColors.savedLine,
                          ),
                        if (state.points.length >= 2)
                          Polyline(
                            points: state.points,
                            strokeWidth: 5,
                            color: AppColors.blue,
                          ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        for (var i = 0; i < state.points.length; i++)
                          _marker(i, state.points.length, state.points[i]),
                      ],
                    ),
                    // OpenStreetMap requires this credit on the map.
                    const RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution('OpenStreetMap contributors'),
                      ],
                    ),
                  ],
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: IconButton.filledTonal(
                      tooltip: 'Close',
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/');
                        }
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _BottomPanel(
            state: state,
            onUndo: viewModel.undo,
            onClear: viewModel.clear,
            onNext: () => context.push('/route-form'),
          ),
        ],
      ),
    );
  }

  Marker _marker(int index, int total, LatLng point) {
    final isFirst = index == 0;
    final isLast = index == total - 1 && total > 1;
    final size = (isFirst || isLast) ? 22.0 : 14.0;
    final fill = isFirst
        ? Colors.white
        : isLast
            ? AppColors.red
            : AppColors.yellow;
    final border = isFirst
        ? AppColors.blue
        : isLast
            ? Colors.white
            : AppColors.ink;
    return Marker(
      point: point,
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: border, width: isFirst ? 5 : 3),
        ),
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.state,
    required this.onUndo,
    required this.onClear,
    required this.onNext,
  });

  final DrawState state;
  final VoidCallback onUndo;
  final VoidCallback onClear;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final count = state.points.length;
    return Material(
      elevation: 8,
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.points.length < 2
                    ? '0.0 km'
                    : 'About ${state.distanceKm.toStringAsFixed(1)} km',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                count == 0
                    ? 'Tap the map to place your start point.'
                    : '$count ${count == 1 ? 'point' : 'points'} placed',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: count == 0 ? null : onUndo,
                      icon: const Icon(Icons.undo),
                      label: const Text('Undo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: count == 0 ? null : onClear,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Clear'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: state.canContinue ? onNext : null,
                child: Text(
                  state.canContinue
                      ? 'Next: add details'
                      : 'Add at least 2 points',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
