import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_bottom_bar.dart';
import '../../auth/view_model/auth_providers.dart';
import '../../auth/view_model/auth_view_model.dart';
import '../../routes/view_model/route_filter_view_model.dart';
import '../../routes/view_model/route_providers.dart';
import '../../saved/view_model/saved_providers.dart';

/// Screen 20: who you are, your numbers, and the account pages.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final name = user?.shownName ?? 'Rider';
    final routesAdded = ref.watch(routesStreamProvider).valueOrNull
            ?.where((r) => user != null && r.authorId == user.uid)
            .length ??
        0;
    final savedCount = ref.watch(savedIdsProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      bottomNavigationBar: const AppBottomBar(current: 3),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.yellow,
                foregroundColor: AppColors.ink,
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _Stat(value: '$routesAdded', label: 'Routes added'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Stat(value: '$savedCount', label: 'Saved routes'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _Tile(
              icon: Icons.route,
              label: 'My routes',
              onTap: () {
                ref
                    .read(routeFilterProvider.notifier)
                    .select(RouteFilter.mine);
                context.go('/routes');
              },
            ),
            _Tile(
              icon: Icons.favorite_border,
              label: 'Saved routes',
              onTap: () => context.push('/favorites'),
            ),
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
            _Tile(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () => context.push('/settings'),
            ),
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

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
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.blue,
            ),
          ),
          Text(label, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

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
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
