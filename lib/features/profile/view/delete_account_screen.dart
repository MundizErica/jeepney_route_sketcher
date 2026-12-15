import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/utils/validators.dart';
import '../../auth/view/auth_widgets.dart';
import '../view_model/profile_view_model.dart';

/// Screen 25: delete your account and your data for good (RA 10173: right to
/// erasure). The password is asked first, so nobody else can do it on your
/// phone. When it works, the router sends the user back to Log in.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(profileViewModelProvider.notifier).reset());
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(profileViewModelProvider.notifier)
        .deleteAccount(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Delete account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFDE8EB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppColors.red),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This cannot be undone. Your account and your data '
                      'will be gone for good.',
                      style: TextStyle(
                        color: AppColors.red,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'What will be deleted',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final line in const [
              'Your account, name and email.',
              'The routes you added.',
              'Your saved routes and the routes you verified.',
              'The notes, reports and feedback you sent, and the notes '
                  'sent to you.',
              'Your privacy consent record.',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(
                        line,
                        style: const TextStyle(
                          color: AppColors.muted,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            if (state.error != null) AuthErrorBox(message: state.error!),
            Form(
              key: _formKey,
              child: PasswordField(
                controller: _password,
                label: 'Your password',
                validator: AuthValidators.passwordNotEmpty,
                textInputAction: TextInputAction.done,
                onSubmitted: _delete,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.red,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: state.isBusy ? null : _delete,
              icon: const Icon(Icons.delete_forever),
              label: Text(state.isBusy ? 'Deleting...' : 'Delete my account'),
            ),
          ],
        ),
      ),
    );
  }
}
