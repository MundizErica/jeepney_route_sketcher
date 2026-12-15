import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../routes/model/route_model.dart';
import '../../routes/view/route_card.dart';
import '../model/route_suggestion.dart';
import '../view_model/review_actions_view_model.dart';
import '../view_model/review_providers.dart';
import 'verification_summary.dart';

/// Screen 18: tell the community whether a route is still correct, or tell
/// the person who added it what is wrong. [route] is null if the page was
/// opened without a route, and a friendly message is shown.
class VerifyRouteScreen extends ConsumerStatefulWidget {
  const VerifyRouteScreen({super.key, required this.route});

  final RouteModel? route;

  @override
  ConsumerState<VerifyRouteScreen> createState() => _VerifyRouteScreenState();
}

class _VerifyRouteScreenState extends ConsumerState<VerifyRouteScreen> {
  final _message = TextEditingController();
  String _type = suggestionTypes.keys.first;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _showError(String message) => setState(() => _error = message);

  Future<void> _toggleVerify(RouteModel route) async {
    setState(() => _error = null);
    final error =
        await ref.read(reviewActionsProvider.notifier).toggleVerify(route);
    if (error != null && mounted) _showError(error);
  }

  Future<void> _send(RouteModel route) async {
    setState(() => _error = null);
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref
        .read(reviewActionsProvider.notifier)
        .suggest(route, _type, _message.text);
    if (!mounted) return;
    if (error != null) {
      _showError(error);
      return;
    }
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Thank you. Your note was sent to the person who '
            'added this route.'),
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
        appBar: AppBar(title: const Text('Verify or suggest edit')),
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
    final isOwner = user != null && route.authorId == user.uid;
    final busy = ref.watch(reviewActionsProvider);
    final verifiers = ref.watch(verifiersProvider(route.id)).valueOrNull;
    final iVerified = user != null && (verifiers?.contains(user.uid) ?? false);

    return Scaffold(
      appBar: AppBar(title: const Text('Verify or suggest edit')),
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
            Text(
              '${route.vehicleType} · ${route.area} · ₱${formatFare(route.fare)}',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE8EB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
            const Text(
              'Is this route still correct?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            VerificationSummary(routeId: route.id),
            const SizedBox(height: 12),
            if (isOwner)
              const Text(
                'You added this route, so you cannot verify it. Other riders can.',
                style: TextStyle(color: AppColors.muted),
              )
            else
              FilledButton.icon(
                onPressed: busy ? null : () => _toggleVerify(route),
                icon: Icon(iVerified ? Icons.undo : Icons.check_circle_outline),
                label: Text(
                  iVerified
                      ? 'You verified this. Tap to undo.'
                      : 'Yes, it is still correct',
                ),
              ),
            const SizedBox(height: 32),
            const Text(
              'Something wrong?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Your note goes to the person who added this route.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            if (isOwner)
              const Text(
                'This is your route. Use "Edit route" to change it.',
                style: TextStyle(color: AppColors.muted),
              )
            else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in suggestionTypes.entries)
                    ChoiceChip(
                      label: Text(entry.value),
                      selected: _type == entry.key,
                      onSelected: (_) => setState(() => _type = entry.key),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _message,
                maxLength: 300,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'What is wrong?',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: busy ? null : () => _send(route),
                icon: const Icon(Icons.send),
                label: const Text('Send suggestion'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
