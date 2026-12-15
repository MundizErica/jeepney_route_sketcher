import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/utils/validators.dart';
import '../view_model/auth_view_model.dart';
import 'auth_widgets.dart';

/// Screen 03: create an account. Right after sign up, the app shows the
/// Privacy consent screen (06), where the privacy notice (RA 10173) is accepted.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    // When this works, the router sees the new user and opens Home by itself.
    await ref.read(authViewModelProvider.notifier).signUp(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          confirmation: _confirm.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authViewModelProvider);

    return AuthScaffold(
      title: 'Create your account',
      subtitle: 'Join riders who draw and share jeepney routes.',
      showBack: true,
      onBack: () => context.go('/welcome'),
      children: [
        if (auth.error != null) AuthErrorBox(message: auth.error!),
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: AuthValidators.name,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: AuthValidators.email,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: 'Password (8+ characters, letters and numbers)',
                validator: AuthValidators.password,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _confirm,
                label: 'Confirm password',
                validator: (value) =>
                    AuthValidators.confirm(_password.text, value),
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Next, you will read and accept our privacy notice.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: auth.isBusy ? null : _submit,
          child: Text(auth.isBusy ? 'Creating account...' : 'Create account'),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Already have an account?',
              style: TextStyle(color: AppColors.muted),
            ),
            TextButton(
              onPressed: () => context.go('/log-in'),
              child: const Text('Log in'),
            ),
          ],
        ),
      ],
    );
  }
}
