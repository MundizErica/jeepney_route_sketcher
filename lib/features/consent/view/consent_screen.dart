import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../auth/view/auth_widgets.dart';
import '../model/consent_record.dart';
import '../view_model/consent_view_model.dart';

/// Screen 06: the privacy notice (Data Privacy Act of 2012, RA 10173).
/// A logged-in user must accept it before using the app. The router sends
/// users here until they have accepted the current version.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(consentViewModelProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                children: [
                  Text(
                    'Your privacy matters',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please read how Jeepney Route Sketcher handles your '
                    'personal data, as required by the Data Privacy Act of '
                    '2012 (RA 10173).',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (state.error != null) AuthErrorBox(message: state.error!),
                  const _Section(
                    title: 'What we keep',
                    lines: [
                      'Your name and email, to run your account.',
                      'The routes you add: name, code, vehicle type, area, '
                          'fare and path.',
                      'The routes you saved, the routes you verified, and '
                          'the notes you send about a route.',
                      'The reports and feedback you send.',
                    ],
                  ),
                  const _Section(
                    title: 'Who can see it',
                    lines: [
                      'Routes you add are public. They show your name as '
                          '"Added by".',
                      'Your email and your saved routes are private to you.',
                      'A note about a route goes only to the person who '
                          'added that route.',
                      'Reports and feedback can be read by the app\'s '
                          'moderators, who check them and may remove a '
                          'route that breaks the rules.',
                    ],
                  ),
                  const _Section(
                    title: 'Why we keep it',
                    lines: [
                      'To show jeepney routes and fares to other riders, and '
                          'to let you manage your own routes.',
                      'We do not track your location, show ads, or sell your '
                          'data.',
                    ],
                  ),
                  const _Section(
                    title: 'Where and how long',
                    lines: [
                      'Your data is stored with Google Firebase (login and '
                          'Cloud Firestore). Google servers may be outside '
                          'the Philippines.',
                      'We keep it until you delete it. You can delete it any '
                          'time in Profile > Privacy and your data.',
                    ],
                  ),
                  const _Section(
                    title: 'Your rights',
                    lines: [
                      'You can see your data, correct your name, and delete '
                          'your account and data.',
                      'You can say no. The app cannot be used without '
                          'agreeing, so you will be logged out.',
                      'You can complain to the National Privacy Commission '
                          '(privacy.gov.ph).',
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Privacy notice version $privacyNoticeVersion',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            // Material (not a colored box) so the checkbox row can paint
            // its tap effect on it.
            Material(
              color: AppColors.background,
              child: Container(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE2DED2))),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _agreed,
                    onChanged: (value) =>
                        setState(() => _agreed = value ?? false),
                    title: const Text(
                      'I have read the privacy notice and I agree.',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  FilledButton(
                    onPressed: _agreed && !state.isBusy
                        ? () => ref
                            .read(consentViewModelProvider.notifier)
                            .accept()
                        : null,
                    child: Text(state.isBusy ? 'Saving...' : 'Agree and continue'),
                  ),
                  TextButton(
                    onPressed: state.isBusy
                        ? null
                        : () => ref
                            .read(consentViewModelProvider.notifier)
                            .declineAndLogOut(),
                    child: const Text('Decline and log out'),
                  ),
                ],
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              padding: const EdgeInsets.only(bottom: 6),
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
