import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/utils/validators.dart';
import '../../draw/view_model/draw_view_model.dart';
import '../model/route_model.dart';
import '../view_model/route_actions_view_model.dart';

/// Screen 14: one form for both Create and Update.
///  - [route] is null  -> Create: the path comes from the Draw screen.
///  - [route] is given -> Update: the form is filled with the saved values.
class RouteFormScreen extends ConsumerStatefulWidget {
  const RouteFormScreen({super.key, this.route});

  final RouteModel? route;

  @override
  ConsumerState<RouteFormScreen> createState() => _RouteFormScreenState();
}

class _RouteFormScreenState extends ConsumerState<RouteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _code;
  late final TextEditingController _fare;
  late String _vehicleType;
  late String _area;

  bool get _isEdit => widget.route != null;

  @override
  void initState() {
    super.initState();
    final route = widget.route;
    _name = TextEditingController(text: route?.name ?? '');
    _code = TextEditingController(text: route?.code ?? '');
    _fare = TextEditingController(text: route == null ? '13' : _fareText(route.fare));
    _vehicleType = route != null && vehicleTypes.contains(route.vehicleType)
        ? route.vehicleType
        : vehicleTypes.first;
    _area = route != null && areas.contains(route.area)
        ? route.area
        : areas.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _fare.dispose();
    super.dispose();
  }

  static String _fareText(double fare) => fare == fare.roundToDouble()
      ? fare.toStringAsFixed(0)
      : fare.toStringAsFixed(2);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(routeActionsProvider.notifier);
    final bool ok;
    if (_isEdit) {
      ok = await actions.update(
        widget.route!,
        name: _name.text,
        code: _code.text,
        vehicleType: _vehicleType,
        area: _area,
        fareText: _fare.text,
      );
    } else {
      ok = await actions.create(
        name: _name.text,
        code: _code.text,
        vehicleType: _vehicleType,
        area: _area,
        fareText: _fare.text,
        path: ref.read(drawViewModelProvider).points,
      );
    }
    if (!mounted) return;

    if (ok) {
      if (!_isEdit) ref.read(drawViewModelProvider.notifier).clear();
      messenger.showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Route updated.' : 'Route published.'),
        ),
      );
      context.go('/routes');
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ref.read(routeActionsProvider).error ?? 'Could not save the route.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final draw = ref.watch(drawViewModelProvider);
    final busy = ref.watch(routeActionsProvider).isBusy;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit route' : 'Add route details')),
      body: !_isEdit && !draw.canContinue
          ? _NeedsPath(onDraw: () => context.go('/draw'))
          : SafeArea(
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  children: [
                    _PathSummary(
                      km: _isEdit ? widget.route!.distanceKm : draw.distanceKm,
                      points: _isEdit ? widget.route!.path.length : draw.points.length,
                      note: _isEdit
                          ? 'The drawn path stays the same when you edit.'
                          : 'Your drawn path',
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      maxLength: RouteValidators.maxNameLength,
                      decoration: const InputDecoration(
                        labelText: 'Route name',
                        hintText: 'Cubao - Quiapo',
                        border: OutlineInputBorder(),
                      ),
                      validator: RouteValidators.name,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Route code (optional)',
                        hintText: 'R-014',
                        border: OutlineInputBorder(),
                      ),
                      validator: RouteValidators.code,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _vehicleType,
                      decoration: const InputDecoration(
                        labelText: 'Vehicle type',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final v in vehicleTypes)
                          DropdownMenuItem(value: v, child: Text(v)),
                      ],
                      onChanged: (v) => setState(() => _vehicleType = v ?? _vehicleType),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _area,
                      decoration: const InputDecoration(
                        labelText: 'Area',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final a in areas)
                          DropdownMenuItem(value: a, child: Text(a)),
                      ],
                      onChanged: (v) => setState(() => _area = v ?? _area),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _fare,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Fare (₱)',
                        border: OutlineInputBorder(),
                      ),
                      validator: RouteValidators.fare,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : _submit,
                      child: Text(
                        busy
                            ? 'Saving...'
                            : (_isEdit ? 'Save changes' : 'Publish route'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _PathSummary extends StatelessWidget {
  const _PathSummary({
    required this.km,
    required this.points,
    required this.note,
  });

  final double km;
  final int points;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DED2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.route, color: AppColors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About ${km.toStringAsFixed(1)} km · $points points',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(note, style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NeedsPath extends StatelessWidget {
  const _NeedsPath({required this.onDraw});

  final VoidCallback onDraw;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.edit_location_alt, size: 56, color: AppColors.muted),
            const SizedBox(height: 16),
            const Text(
              'Draw the route on the map first. You need at least 2 points.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onDraw, child: const Text('Draw a route')),
          ],
        ),
      ),
    );
  }
}
