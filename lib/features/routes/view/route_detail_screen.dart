import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../model/route_model.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../review/view/verification_summary.dart';
import '../../saved/view/save_route_button.dart';
import 'delete_route_dialog.dart';
import 'route_card.dart';

/// Screen 12: everything about one route, with its path on a map.
/// [route] is null if the page was opened without a route (for example,
/// after a browser refresh), and a friendly message is shown.
class RouteDetailScreen extends ConsumerWidget {
  const RouteDetailScreen({super.key, required this.route});

  final RouteModel? route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = route;
    if (r == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Route details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('This route could not be opened.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/routes'),
                  child: const Text('Back to routes'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final user = ref.watch(currentUserProvider);
    final isOwner = user != null && r.authorId == user.uid;
    final studentFare = r.fare * 0.8;
    final date = '${r.createdAt.year}-'
        '${r.createdAt.month.toString().padLeft(2, '0')}-'
        '${r.createdAt.day.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Route details'),
        actions: [SaveRouteButton(routeId: r.id)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(height: 260, child: _RouteMap(route: r)),
            ),
            const SizedBox(height: 20),
            Text(
              r.name,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (r.code.isNotEmpty) Chip(label: Text(r.code)),
                Chip(label: Text(r.vehicleType)),
                Chip(label: Text(r.area)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _Info(
                    label: 'Regular fare',
                    value: '₱${formatFare(r.fare)}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Info(
                    label: 'Student / senior / PWD (20% off)',
                    value: '₱${studentFare.toStringAsFixed(2)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Info(
                    label: 'Distance',
                    value: '${r.distanceKm.toStringAsFixed(1)} km',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Info(label: 'Added on', value: date),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Info(
              label: 'Added by',
              value: r.authorName.isEmpty ? 'Unknown' : r.authorName,
            ),
            const SizedBox(height: 12),
            VerificationSummary(routeId: r.id),
            if (!isOwner) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => context.push('/report-route', extra: r),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Verify or suggest edit'),
              ),
              TextButton.icon(
                onPressed: () => context.push('/report-problem', extra: r),
                icon: const Icon(Icons.flag_outlined),
                label: const Text('Report this route'),
              ),
            ],
            // The person who added the route sees what riders told them.
            if (isOwner) OwnerSuggestions(routeId: r.id),
            // Only the person who added the route can edit or delete it.
            if (isOwner) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push('/route-form', extra: r),
              icon: const Icon(Icons.edit),
              label: const Text('Edit route'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                final deleted = await confirmAndDeleteRoute(context, ref, r);
                if (deleted && context.mounted) context.go('/routes');
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete route'),
            ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.route});

  final RouteModel route;

  @override
  Widget build(BuildContext context) {
    final path = route.path;
    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: path,
          padding: const EdgeInsets.all(40),
        ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.jeepney_route_sketcher',
        ),
        PolylineLayer(
          polylines: [
            Polyline(points: path, strokeWidth: 5, color: AppColors.blue),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: path.first,
              width: 22,
              height: 22,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(
                    BorderSide(color: AppColors.blue, width: 5),
                  ),
                ),
              ),
            ),
            Marker(
              point: path.last,
              width: 22,
              height: 22,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(
                    BorderSide(color: Colors.white, width: 3),
                  ),
                ),
              ),
            ),
          ],
        ),
        // OpenStreetMap requires this credit on the map.
        const RichAttributionWidget(
          attributions: [
            TextSourceAttribution('OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});

  final String label;
  final String value;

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
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
