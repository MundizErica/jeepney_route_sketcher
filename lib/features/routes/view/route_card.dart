import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../model/route_model.dart';

/// Shows a fare as "13" or "13.50".
String formatFare(double fare) => fare == fare.roundToDouble()
    ? fare.toStringAsFixed(0)
    : fare.toStringAsFixed(2);

/// One route in a list. Used on Home, Routes and Search.
class RouteCard extends StatelessWidget {
  const RouteCard({
    super.key,
    required this.route,
    required this.onTap,
    this.trailing,
  });

  final RouteModel route;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title =
        route.code.isEmpty ? route.name : '${route.code}  ${route.name}';
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2DED2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        onTap: onTap,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${route.vehicleType} · ${route.area}\n'
            '₱${formatFare(route.fare)} · ${route.distanceKm.toStringAsFixed(1)} km',
            style: const TextStyle(color: AppColors.muted, height: 1.4),
          ),
        ),
        isThreeLine: true,
        trailing: trailing ?? const Icon(Icons.chevron_right),
      ),
    );
  }
}
