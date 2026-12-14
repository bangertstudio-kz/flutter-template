/// Navigation helpers that do not pick a router for you.
///
/// Pattern: each feature declares an interface of the places it can open
/// (`abstract interface class ChatLocations { void openChat(BuildContext c, String id); }`),
/// the app implements it with its router, and the feature reads it with
/// [LocationsScope.of]. Features never import the router or each other.
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Hands a feature's locations interface [T] down the tree.
class LocationsScope<T extends Object> extends InheritedWidget {
  const LocationsScope({
    super.key,
    required this.locations,
    required super.child,
  });

  final T locations;

  static T of<T extends Object>(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<LocationsScope<T>>();
    assert(scope != null, 'No LocationsScope<$T> above this widget');
    return scope!.locations;
  }

  @override
  bool updateShouldNotify(LocationsScope<T> oldWidget) =>
      locations != oldWidget.locations;
}

/// A shareable link to [location] (a route path like `/chat/42`).
///
/// On web it keeps the page's origin and path and replaces the fragment, so
/// a build served under `/app/` stays there; elsewhere it uses [webAppUrl].
Uri appLink(String location, {required String webAppUrl}) => kIsWeb
    ? Uri.base.replace(fragment: location)
    : Uri.parse('$webAppUrl/#$location');
