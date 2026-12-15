import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/model/route_model.dart';

/// How the results are put in order.
enum SearchSort { bestMatch, cheapest, shortest, newest }

/// What the user typed in the search screen.
class SearchFilter {
  const SearchFilter({
    this.from = '',
    this.to = '',
    this.vehicleType,
    this.sort = SearchSort.bestMatch,
  });

  final String from;
  final String to;

  /// null means "all vehicle types".
  final String? vehicleType;

  final SearchSort sort;
}

/// Splits a route name like "Cubao - Quiapo" into its two ends.
final _nameSeparator = RegExp(r'\s*(?:-|–|—|→|>)\s*');

bool _matchesText(RouteModel route, String text) {
  if (text.isEmpty) return true;
  return route.name.toLowerCase().contains(text) ||
      route.code.toLowerCase().contains(text) ||
      route.area.toLowerCase().contains(text);
}

/// Keeps only the routes that match the filter. Pure function, easy to test.
/// "From" and "To" are both optional. When both are filled, both must match
/// the route's name, code or area (not case sensitive).
List<RouteModel> filterRoutes(
  List<RouteModel> routes, {
  String from = '',
  String to = '',
  String? vehicleType,
}) {
  final fromText = from.trim().toLowerCase();
  final toText = to.trim().toLowerCase();

  return routes.where((route) {
    if (vehicleType != null && route.vehicleType != vehicleType) return false;
    return _matchesText(route, fromText) && _matchesText(route, toText);
  }).toList();
}

/// How well a route fits the search. Higher is better, 0 means no search text.
///  +1 for each of From and To that the route matches,
///  +3 more when the route runs From -> To, in that order,
///  +2 more when it runs To -> From (jeepneys usually run both ways).
int matchScore(RouteModel route, {String from = '', String to = ''}) {
  final f = from.trim().toLowerCase();
  final t = to.trim().toLowerCase();
  if (f.isEmpty && t.isEmpty) return 0;

  var score = 0;
  if (f.isNotEmpty && _matchesText(route, f)) score += 1;
  if (t.isNotEmpty && _matchesText(route, t)) score += 1;

  if (f.isNotEmpty && t.isNotEmpty) {
    final parts = route.name
        .toLowerCase()
        .split(_nameSeparator)
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      final first = parts.first;
      final last = parts.last;
      if (first.contains(f) && last.contains(t)) {
        score += 3;
      } else if (first.contains(t) && last.contains(f)) {
        score += 2;
      }
    }
  }
  return score;
}

/// The routes for the results screen: filtered, then put in order.
List<RouteModel> searchRoutes(List<RouteModel> routes, SearchFilter filter) {
  final list = filterRoutes(
    routes,
    from: filter.from,
    to: filter.to,
    vehicleType: filter.vehicleType,
  );
  switch (filter.sort) {
    case SearchSort.bestMatch:
      list.sort((a, b) {
        final byScore = matchScore(b, from: filter.from, to: filter.to)
            .compareTo(matchScore(a, from: filter.from, to: filter.to));
        return byScore != 0 ? byScore : b.createdAt.compareTo(a.createdAt);
      });
    case SearchSort.cheapest:
      list.sort((a, b) => a.fare.compareTo(b.fare));
    case SearchSort.shortest:
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    case SearchSort.newest:
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  return list;
}

/// When nothing matches both places, these routes match at least one of them.
/// The rider may be able to take one and change to another.
List<RouteModel> partialMatches(List<RouteModel> routes, SearchFilter filter) {
  final f = filter.from.trim().toLowerCase();
  final t = filter.to.trim().toLowerCase();
  if (f.isEmpty || t.isEmpty) return const [];
  return routes.where((r) {
    if (filter.vehicleType != null && r.vehicleType != filter.vehicleType) {
      return false;
    }
    return _matchesText(r, f) || _matchesText(r, t);
  }).toList();
}

/// The "ViewModel" of the search screens: holds the filter and its actions.
class SearchViewModel extends Notifier<SearchFilter> {
  @override
  SearchFilter build() => const SearchFilter();

  void setFrom(String value) => state = SearchFilter(
        from: value,
        to: state.to,
        vehicleType: state.vehicleType,
        sort: state.sort,
      );

  void setTo(String value) => state = SearchFilter(
        from: state.from,
        to: value,
        vehicleType: state.vehicleType,
        sort: state.sort,
      );

  void setVehicleType(String? value) => state = SearchFilter(
        from: state.from,
        to: state.to,
        vehicleType: value,
        sort: state.sort,
      );

  void setSort(SearchSort value) => state = SearchFilter(
        from: state.from,
        to: state.to,
        vehicleType: state.vehicleType,
        sort: value,
      );

  /// Swaps From and To (to search the way back).
  void swap() => state = SearchFilter(
        from: state.to,
        to: state.from,
        vehicleType: state.vehicleType,
        sort: state.sort,
      );

  void clear() => state = const SearchFilter();
}

final searchProvider = NotifierProvider<SearchViewModel, SearchFilter>(
  SearchViewModel.new,
);
