import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/route_model.dart';

/// The three lists on the Routes screen.
enum RouteFilter { all, mine, saved }

/// Keeps the chip the user picked (All, My routes or Saved).
class RouteFilterViewModel extends Notifier<RouteFilter> {
  @override
  RouteFilter build() => RouteFilter.all;

  void select(RouteFilter filter) => state = filter;
}

final routeFilterProvider =
    NotifierProvider<RouteFilterViewModel, RouteFilter>(RouteFilterViewModel.new);

/// Picks the routes to show. A pure function, so it is easy to test.
List<RouteModel> applyRouteFilter(
  List<RouteModel> routes,
  RouteFilter filter, {
  required String? userId,
  required Set<String> savedIds,
}) {
  switch (filter) {
    case RouteFilter.all:
      return routes;
    case RouteFilter.mine:
      if (userId == null) return const [];
      return routes.where((r) => r.authorId == userId).toList();
    case RouteFilter.saved:
      return routes.where((r) => savedIds.contains(r.id)).toList();
  }
}
