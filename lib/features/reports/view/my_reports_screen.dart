import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/state_views.dart';
import '../model/report.dart';
import '../view_model/report_actions_view_model.dart';
import '../view_model/report_providers.dart';

/// Screen 27: the reports you sent, and a way to take one back.
class MyReportsScreen extends ConsumerWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(myReportsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My reports')),
      body: SafeArea(
        child: reports.when(
          loading: () => const LoadingSkeleton(count: 3),
          error: (_, __) => ErrorState(
            offline: true,
            onRetry: () => ref.invalidate(myReportsProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const EmptyState(
                icon: Icons.flag_outlined,
                title: 'No reports yet',
                message: 'Open a route and tap "Report this route" if '
                    'something is wrong with it.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) => _ReportCard(report: list[i]),
            );
          },
        ),
      ),
    );
  }
}

class _ReportCard extends ConsumerWidget {
  const _ReportCard({required this.report});

  final RouteReport report;

  Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Take back this report?'),
        content: const Text('A moderator will no longer see it.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Take it back'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    final error = await ref.read(reportActionsProvider.notifier).withdraw(report.id);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = report.createdAt;
    final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DED2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  report.routeName.isEmpty ? 'A route' : report.routeName,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                switch (report.status) {
                  'open' => 'Waiting',
                  'resolved' => 'Route removed',
                  _ => 'Checked',
                },
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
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
            'Sent $date',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _withdraw(context, ref),
              child: const Text('Take back'),
            ),
          ),
        ],
      ),
    );
  }
}
