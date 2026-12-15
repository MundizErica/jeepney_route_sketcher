import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../auth/view/auth_widgets.dart';
import '../../routes/model/route_model.dart';
import '../model/report.dart';
import '../view_model/report_actions_view_model.dart';

/// Screen 26: report a route (fake, wrong, unsafe or offensive).
/// [route] is null if the page was opened without a route.
class ReportProblemScreen extends ConsumerStatefulWidget {
  const ReportProblemScreen({super.key, required this.route});

  final RouteModel? route;

  @override
  ConsumerState<ReportProblemScreen> createState() =>
      _ReportProblemScreenState();
}

class _ReportProblemScreenState extends ConsumerState<ReportProblemScreen> {
  final _details = TextEditingController();
  String _reason = reportReasons.keys.first;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send(RouteModel route) async {
    setState(() => _error = null);
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref
        .read(reportActionsProvider.notifier)
        .reportRoute(route, _reason, _details.text);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Thank you. Your report was sent. You can see it in '
            'Settings > My reports.'),
      ),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/routes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    if (route == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Report a problem')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Open a route first, then tap "Report this route".'),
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

    final busy = ref.watch(reportActionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Report a problem')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Text(
              route.name,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Reports are checked by a moderator. To tell the person who '
              'added the route about a small mistake, use "Verify or suggest '
              'edit" instead.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            if (_error != null) AuthErrorBox(message: _error!),
            const Text(
              'What is the problem?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in reportReasons.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _reason == entry.key,
                    onSelected: (_) => setState(() => _reason = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _details,
              maxLength: 300,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Details (optional)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: busy ? null : () => _send(route),
              icon: const Icon(Icons.flag_outlined),
              label: Text(busy ? 'Sending...' : 'Send report'),
            ),
          ],
        ),
      ),
    );
  }
}
