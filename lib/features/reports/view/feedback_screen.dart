import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../auth/view/auth_widgets.dart';
import '../model/report.dart';
import '../view_model/report_actions_view_model.dart';

/// Screen 28: send feedback about the app.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _message = TextEditingController();
  String _category = feedbackCategories.keys.first;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _error = null);
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref
        .read(reportActionsProvider.notifier)
        .sendFeedback(_category, _message.text);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Thank you for your feedback.')),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(reportActionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Send feedback')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            const Text(
              'Tell us what to fix or add. We read every note.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            if (_error != null) AuthErrorBox(message: _error!),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in feedbackCategories.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _category == entry.key,
                    onSelected: (_) => setState(() => _category = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _message,
              maxLength: 500,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Your feedback',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: busy ? null : _send,
              icon: const Icon(Icons.send),
              label: Text(busy ? 'Sending...' : 'Send feedback'),
            ),
          ],
        ),
      ),
    );
  }
}
