import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../model/route_model.dart';
import '../view_model/route_actions_view_model.dart';

/// Delete: ask first, then remove, then tell the user what happened.
/// Returns true only when the route was really deleted.
Future<bool> confirmAndDeleteRoute(
  BuildContext context,
  WidgetRef ref,
  RouteModel route,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete this route?'),
      content: Text(
        '"${route.name}" will be removed for everyone. '
        'This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.red,
            minimumSize: const Size(0, 44),
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  final deleted =
      await ref.read(routeActionsProvider.notifier).delete(route.id);
  final error = ref.read(routeActionsProvider).error;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        deleted ? 'Deleted "${route.name}".' : (error ?? 'Could not delete.'),
      ),
    ),
  );
  return deleted;
}
