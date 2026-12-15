import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../auth/view/auth_widgets.dart';
import '../../consent/view_model/consent_providers.dart';
import '../view_model/profile_view_model.dart';

/// Screen 24: what the app stores, a copy of it, and deleting it.
/// This is how the app respects the right to access and the right to erasure
/// of the Data Privacy Act (RA 10173).
class PrivacyDataScreen extends ConsumerStatefulWidget {
  const PrivacyDataScreen({super.key});

  @override
  ConsumerState<PrivacyDataScreen> createState() => _PrivacyDataScreenState();
}

class _PrivacyDataScreenState extends ConsumerState<PrivacyDataScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(profileViewModelProvider.notifier).reset());
  }

  Future<void> _showMyData() async {
    final text = await ref.read(profileViewModelProvider.notifier).exportMyData();
    if (text == null || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your data'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: text));
              messenger.showSnackBar(
                const SnackBar(content: Text('Copied. Paste it in a note.')),
              );
            },
            child: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy and your data')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            if (state.error != null) AuthErrorBox(message: state.error!),
            const _ConsentLine(),
            const SizedBox(height: 12),
            const _InfoCard(
              title: 'What we keep',
              lines: [
                'Your name and email, to run your account.',
                'The routes you add: name, fare, vehicle type, area and path.',
                'The routes you saved.',
              ],
            ),
            const SizedBox(height: 12),
            const _InfoCard(
              title: 'Your rights (RA 10173)',
              lines: [
                'You can see what we keep about you.',
                'You can fix your name in Edit profile.',
                'You can delete your account and your data.',
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: state.isBusy ? null : _showMyData,
              icon: const Icon(Icons.description_outlined),
              label: const Text('See and copy my data'),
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
              onPressed: state.isBusy ? null : () => context.push('/delete-account'),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete my account and data'),
            ),
          ],
        ),
      ),
    );
  }
}

/// "You agreed to privacy notice 1.0 on 2026-12-06."
class _ConsentLine extends ConsumerWidget {
  const _ConsentLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(consentProvider).valueOrNull;
    if (record == null) return const SizedBox.shrink();
    final d = record.acceptedAt;
    final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DED2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_outlined, color: AppColors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'You agreed to privacy notice ${record.version} on $date.',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.lines});

  final String title;
  final List<String> lines;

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
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: const TextStyle(color: AppColors.muted, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }
}
