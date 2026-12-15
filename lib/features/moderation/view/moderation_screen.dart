import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../reports/model/report.dart';
import '../../routes/model/route_model.dart';
import '../../routes/view_model/route_providers.dart';
import '../view_model/moderation_actions_view_model.dart';
import '../view_model/moderation_providers.dart';

/// Screen 19: moderators check the reports riders sent about routes.
class ModerationScreen extends ConsumerWidget {
  const ModerationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Moderation')),
      body: SafeArea(
        child: isAdmin.when(
          loading: () => const LoadingSkeleton(count: 3),
          error: (_, __) => const _NoAccess(),
          data: (yes) => yes ? const _Reports() : const _NoAccess(),
        ),
      ),
    );
  }
}

class _NoAccess extends StatelessWidget {
  const _NoAccess();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.lock_outline,
      title: 'Moderators only',
      message: 'This page is for the people who check reports.',
    );
  }
}

class _Reports extends ConsumerWidget {
  const _Reports();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(allReportsProvider);
    final routes = ref.watch(routesStreamProvider).valueOrNull ?? const [];

    return reports.when(
      loading: () => const LoadingSkeleton(count: 3),
      error: (_, __) => ErrorState(
        offline: true,
        onRetry: () => ref.invalidate(allReportsProvider),
      ),
      data: (list) {
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.verified_outlined,
            title: 'No reports',
            message: 'When a rider reports a route, it shows up here.',
          );
        }
        final open = list.where((r) => r.status == 'open').toList();
        final done = list.where((r) => r.status != 'open').toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            _Heading('To check (${open.length})'),
            if (open.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'You are all caught up.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            for (final r in open) _ReportCard(report: r, routes: routes),
            if (done.isNotEmpty) ...[
              _Heading('Checked (${done.length})'),
              for (final r in done) _ReportCard(report: r, routes: routes),
            ],
          ],
        );
      },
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

class _ReportCard extends ConsumerWidget {
  const _ReportCard({required this.report, required this.routes});

  final RouteReport report;
  final List<RouteModel> routes;

  void _tell(ScaffoldMessengerState messenger, String? error) {
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this route?'),
        content: Text(
          '"${report.routeName}" will be deleted for everyone. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove route'),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    final error =
        await ref.read(moderationActionsProvider.notifier).removeRoute(report);
    _tell(messenger, error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    RouteModel? route;
    for (final r in routes) {
      if (r.id == report.routeId) route = r;
    }
    final isOpen = report.status == 'open';
    final d = report.createdAt;
    final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    final outcome = switch (report.status) {
      'dismissed' => 'No action needed',
      'resolved' => 'Route removed',
      _ => '',
    };
    final actions = ref.read(moderationActionsProvider.notifier);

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
            report.routeName.isEmpty ? 'A route' : report.routeName,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            report.reasonLabel,
            style: const TextStyle(
              color: AppColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (report.details.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(report.details),
          ],
          const SizedBox(height: 6),
          Text(
            'Reported by '
            '${report.reporterName.isEmpty ? 'a rider' : report.reporterName}'
            ' · $date',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          if (!isOpen && outcome.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              outcome,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (route != null)
                TextButton(
                  onPressed: () => context.push('/route-detail', extra: route),
                  child: const Text('Open route'),
                )
              else if (isOpen)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'This route is already gone.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              if (isOpen) ...[
                TextButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    _tell(messenger, await actions.dismiss(report));
                  },
                  child: const Text('No action needed'),
                ),
                if (route != null)
                  TextButton(
                    style:
                        TextButton.styleFrom(foregroundColor: AppColors.red),
                    onPressed: () => _remove(context, ref),
                    child: const Text('Remove route'),
                  ),
              ] else
                TextButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    _tell(messenger, await actions.reopen(report));
                  },
                  child: const Text('Check again'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
