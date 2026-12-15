import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../auth/view_model/auth_view_model.dart';
import '../../consent/model/consent_record.dart';
import '../../moderation/view_model/moderation_providers.dart';

const appVersion = '0.1.0';

/// Screen 23: settings. Account pages, the privacy notice, About, Log out.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const _Heading('Account'),
            _Tile(
              icon: Icons.edit_outlined,
              label: 'Edit profile',
              onTap: () => context.push('/edit-profile'),
            ),
            _Tile(
              icon: Icons.privacy_tip_outlined,
              label: 'Privacy and your data',
              onTap: () => context.push('/privacy-data'),
            ),
            const _Heading('Help'),
            _Tile(
              icon: Icons.flag_outlined,
              label: 'My reports',
              onTap: () => context.push('/my-reports'),
            ),
            _Tile(
              icon: Icons.feedback_outlined,
              label: 'Send feedback',
              onTap: () => context.push('/feedback'),
            ),
            if (ref.watch(isAdminProvider).valueOrNull ?? false) ...[
              const _Heading('Moderator'),
              _Tile(
                icon: Icons.shield_outlined,
                label: 'Moderation',
                onTap: () => context.push('/moderation'),
              ),
            ],
            const _Heading('About'),
            _Tile(
              icon: Icons.info_outline,
              label: 'About Jeepney Route Sketcher',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Jeepney Route Sketcher',
                applicationVersion: appVersion,
                children: const [
                  SizedBox(height: 8),
                  Text('Draw it. Share it. Ride it.'),
                  SizedBox(height: 8),
                  Text(
                    'Riders draw jeepney routes on a map and share them, so '
                    'other riders can find where a jeepney goes and what the '
                    'fare is. Map data from OpenStreetMap contributors.',
                  ),
                ],
              ),
            ),
            const _Tile(
              icon: Icons.description_outlined,
              label: 'Privacy notice version $privacyNoticeVersion',
            ),
            const _Tile(
              icon: Icons.new_releases_outlined,
              label: 'App version $appVersion',
            ),
            const SizedBox(height: 12),
            _Tile(
              icon: Icons.logout,
              label: 'Log out',
              onTap: () => ref.read(authViewModelProvider.notifier).logOut(),
            ),
          ],
        ),
      ),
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
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        margin: EdgeInsets.zero,
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2DED2)),
        ),
        child: ListTile(
          leading: Icon(icon, color: AppColors.ink),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          trailing: onTap == null ? null : const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
