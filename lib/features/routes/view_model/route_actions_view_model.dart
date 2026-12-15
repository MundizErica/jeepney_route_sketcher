import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/utils/validators.dart';
import '../../auth/view_model/auth_providers.dart';
import '../model/route_model.dart';
import 'route_providers.dart';

/// What the screens need to know while an action is running.
class RouteActionsState {
  const RouteActionsState({this.isBusy = false, this.error});

  final bool isBusy;
  final String? error;
}

/// The "ViewModel" for creating, updating and deleting routes.
/// It validates the input, calls the repository, and turns every failure into
/// a message in [RouteActionsState.error]. Each action returns true on success.
class RouteActionsViewModel extends Notifier<RouteActionsState> {
  @override
  RouteActionsState build() => const RouteActionsState();

  // ---- CREATE ----
  Future<bool> create({
    required String name,
    required String code,
    required String vehicleType,
    required String area,
    required String fareText,
    required List<LatLng> path,
  }) {
    return _run(() async {
      _validate(name: name, code: code, fareText: fareText, path: path);
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user == null) {
        throw const RouteValidationException('Please log in to add a route.');
      }
      final now = DateTime.now();
      await ref.read(routeRepositoryProvider).create(
            RouteModel(
              id: '',
              name: name.trim(),
              code: code.trim(),
              vehicleType: vehicleType,
              area: area,
              fare: double.parse(fareText.trim()),
              authorId: user.uid,
              authorName: user.shownName,
              path: path,
              createdAt: now,
            ),
          );
    });
  }

  // ---- UPDATE ----
  Future<bool> update(
    RouteModel original, {
    required String name,
    required String code,
    required String vehicleType,
    required String area,
    required String fareText,
  }) {
    return _run(() async {
      // The path is not checked again here. It does not change on update.
      _validate(name: name, code: code, fareText: fareText);
      await ref.read(routeRepositoryProvider).update(
            original.copyWith(
              name: name.trim(),
              code: code.trim(),
              vehicleType: vehicleType,
              area: area,
              fare: double.parse(fareText.trim()),
              updatedAt: DateTime.now(),
            ),
          );
    });
  }

  // ---- DELETE ----
  Future<bool> delete(String id) {
    return _run(() => ref.read(routeRepositoryProvider).delete(id));
  }

  void _validate({
    required String name,
    required String code,
    required String fareText,
    List<LatLng>? path,
  }) {
    final problem = RouteValidators.name(name) ??
        RouteValidators.code(code) ??
        RouteValidators.fare(fareText) ??
        (path == null ? null : RouteValidators.path(path));
    if (problem != null) throw RouteValidationException(problem);
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const RouteActionsState(isBusy: true);
    try {
      await action();
      state = const RouteActionsState();
      return true;
    } on RouteValidationException catch (e) {
      state = RouteActionsState(error: e.message);
    } on RouteRepositoryException catch (e) {
      state = RouteActionsState(error: e.message);
    } catch (_) {
      state = const RouteActionsState(
        error: 'Something went wrong. Please try again.',
      );
    }
    return false;
  }
}

final routeActionsProvider =
    NotifierProvider<RouteActionsViewModel, RouteActionsState>(
  RouteActionsViewModel.new,
);
