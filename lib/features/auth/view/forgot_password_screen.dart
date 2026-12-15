import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/validators.dart';
import '../view_model/auth_view_model.dart';
import 'auth_widgets.dart';

/// Screen 05: ask for a password reset link by email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authViewModelProvider.notifier)
        .sendPasswordReset(_email.text);
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authViewModelProvider);

    return AuthScaffold(
      title: 'Forgot your password?',
      subtitle: 'Enter your email and we will send you a link to choose a '
          'new password.',
      showBack: true,
      onBack: () => context.go('/log-in'),
      children: [
        if (auth.error != null) AuthErrorBox(message: auth.error!),
        if (_sent)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'If this email has an account, a reset link is on its way. '
              'Check your inbox and your spam folder.',
            ),
          )
        else
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              validator: AuthValidators.email,
            ),
          ),
        const SizedBox(height: 24),
        if (!_sent)
          FilledButton(
            onPressed: auth.isBusy ? null : _submit,
            child: Text(auth.isBusy ? 'Sending...' : 'Send reset link'),
          ),
        TextButton(
          onPressed: () => context.go('/log-in'),
          child: const Text('Back to log in'),
        ),
      ],
    );
  }
}
