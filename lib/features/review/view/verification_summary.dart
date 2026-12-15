import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../model/route_suggestion.dart';
import '../view_model/review_providers.dart';

/// "Verified by 3 riders". Shown on the route details and the verify screen.
class VerificationSummary extends ConsumerWidget {
  const VerificationSummary({super.key, required this.routeId});

  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(verifiersProvider(routeId)).valueOrNull?.length ?? 0;
    final text = count == 0
        ? 'Not verified yet'
        : 'Verified by $count ${count == 1 ? 'rider' : 'riders'}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DED2)),
      ),
      child: Row(
        children: [
          Icon(
            count == 0 ? Icons.help_outline : Icons.verified,
            color: count == 0 ? AppColors.muted : AppColors.blue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// What riders told the person who added the route. Only that person sees
/// this, and nothing is shown when there are no suggestions.
class OwnerSuggestions extends ConsumerWidget {
  const OwnerSuggestions({super.key, required this.routeId});

  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(suggestionsProvider(routeId)).valueOrNull ??
        const <RouteSuggestion>[];
    if (list.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          'Suggestions from riders (${list.length})',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final s in list) ...[
          Container(
            width: double.infinity,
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
                  s.typeLabel,
                  style: const TextStyle(
                    color: AppColors.blue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(s.message),
                const SizedBox(height: 4),
                Text(
                  '${s.authorName.isEmpty ? 'A rider' : s.authorName} · '
                  '${s.createdAt.year}-'
                  '${s.createdAt.month.toString().padLeft(2, '0')}-'
                  '${s.createdAt.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
