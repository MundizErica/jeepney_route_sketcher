import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../review/model/route_suggestion.dart';
import '../../review/view_model/review_providers.dart';
import '../../routes/model/route_model.dart';
import '../../routes/view_model/route_providers.dart';
import '../view_model/notification_actions_view_model.dart';

/// Screen 22: notes riders sent about the routes you added.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(myInboxProvider);
    final routes = ref.watch(routesStreamProvider).valueOrNull ?? const [];
    final error = ref.watch(notificationActionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: SafeArea(
        child: inbox.when(
          loading: () => const LoadingSkeleton(),
          error: (_, __) => ErrorState(
            offline: true,
            onRetry: () => ref.invalidate(myInboxProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const EmptyState(
                icon: Icons.notifications_none,
                title: 'No notifications yet',
                message: 'When a rider sends a note about a route you added, '
                    'it shows up here.',
              );
            }
            final open = list.where((s) => s.isOpen).toList();
            final done = list.where((s) => !s.isOpen).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      error,
                      style: const TextStyle(color: AppColors.red),
                    ),
                  ),
                _Heading('New (${open.length})'),
                if (open.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'You are all caught up.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                for (final s in open) _NoteCard(note: s, routes: routes),
                if (done.isNotEmpty) ...[
                  _Heading('Done (${done.length})'),
                  for (final s in done) _NoteCard(note: s, routes: routes),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note, required this.routes});

  final RouteSuggestion note;
  final List<RouteModel> routes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    RouteModel? route;
    for (final r in routes) {
      if (r.id == note.routeId) route = r;
    }
    final d = note.createdAt;
    final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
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
            route?.name ?? 'A route that was removed',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            note.typeLabel,
            style: const TextStyle(
              color: AppColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(note.message),
          const SizedBox(height: 6),
          Text(
            '${note.authorName.isEmpty ? 'A rider' : note.authorName} · $date',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (route != null)
                TextButton(
                  onPressed: () =>
                      context.push('/route-detail', extra: route),
                  child: const Text('Open route'),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => ref
                    .read(notificationActionsProvider.notifier)
                    .setDone(note.id, done: note.isOpen),
                child: Text(note.isOpen ? 'Mark as done' : 'Move back to new'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
