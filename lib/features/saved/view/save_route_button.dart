import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../view_model/saved_actions_view_model.dart';
import '../view_model/saved_providers.dart';

/// The heart button. Filled = saved. Tap to save or to remove.
class SaveRouteButton extends ConsumerWidget {
  const SaveRouteButton({super.key, required this.routeId});

  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved =
        ref.watch(savedIdsProvider).valueOrNull?.contains(routeId) ?? false;

    return IconButton(
      tooltip: isSaved ? 'Remove from saved' : 'Save route',
      icon: Icon(
        isSaved ? Icons.favorite : Icons.favorite_border,
        color: isSaved ? AppColors.red : AppColors.muted,
      ),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final actions = ref.read(savedActionsProvider.notifier);
        final error = await actions.toggle(routeId);
        if (error != null) {
          messenger.showSnackBar(SnackBar(content: Text(error)));
        }
      },
    );
  }
}
