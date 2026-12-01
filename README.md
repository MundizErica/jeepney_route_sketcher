# Jeepney Route Sketcher (Flutter)

Draw it. Share it. Ride it.

This is the starter project (step 1 of the plan). It uses **MVVM** with
**Riverpod** and **go_router**, and a feature-first folder structure.

## What is in it

- App setup: theme (brand colors), router with **all 32 screens** as paths.
- A developer screen list at `/` to click through every screen.
- **Screen 13 (Draw a route) is real:** tap the map to add points, Undo,
  Clear, see the distance, and Save. Saving goes through a repository that
  stores the path as an encoded text line, the same way Firestore will.
- 10 unit tests (polyline codec, DrawViewModel, screen list).

## Folder structure

```
lib/
  main.dart                      starts the app inside a ProviderScope
  app/                           app.dart, router.dart, screens.dart, theme.dart
  core/
    utils/polyline_codec.dart    path <-> text line
    widgets/placeholder_screen.dart
  features/
    dev/view/                    developer screen list
    routes/
      model/                     route_model.dart, route_repository.dart
      view_model/                route_providers.dart (which repository to use)
    draw/
      view_model/                draw_view_model.dart
      view/                      draw_screen.dart
test/                            3 test files
```

MVVM rules used here:

1. A **View** (screen) never talks to Firebase. It shows the ViewModel state.
2. A **ViewModel** never imports widgets. It holds state and actions.
3. A **Repository** is the only code that knows where data is stored.

## Setup (on your computer)

1. Install Flutter: https://docs.flutter.dev/get-started/install, then run
   `flutter doctor` and fix anything it reports.
2. Create the project shell (this makes the android/ios folders):

   ```
   flutter create --org com.yourname jeepney_route_sketcher
   ```

3. Inside the new `jeepney_route_sketcher` folder, **delete** `lib/` and
   `test/`, then copy these from this starter into it, replacing what is there:
   `lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`.
4. Get packages and run the tests:

   ```
   flutter pub get
   flutter test
   ```

   Expected: 10 tests pass.
5. Run the app on an Android emulator or a phone: `flutter run`.

## Try this first (the "risk test")

1. Open **13 Draw a route** from the screen list.
2. Tap the map at least 2 times. A blue line and markers appear.
3. Press **Save route (demo)**. A message appears, and the saved line stays
   on the map in dark gray. That proves draw, save, and load back works.

## Notes

- Map tiles come from OpenStreetMap. Keep the credit on the map. Their public
  server is fine for development and a class demo only.
- In `draw_screen.dart`, change `userAgentPackageName` to your real app id
  (`applicationId` in `android/app/build.gradle`).
- Debug builds can use the internet automatically. For a **release** build, add
  `<uses-permission android:name="android.permission.INTERNET"/>` to
  `android/app/src/main/AndroidManifest.xml`.
- Saved routes live in memory only. They disappear when the app restarts.
  That changes when we add Firestore.

## Next steps

1. Run the app and the tests, and tell me any error you see.
2. Add **Trace path** mode (drag a finger to draw).
3. Create the Firebase project, run `flutterfire configure`, and write
   `FirestoreRouteRepository` (change one line in `route_providers.dart`).
4. Build Sign up, Log in, and the consent screen.
5. Build the route list and details screens.


## CRUD feature: Routes (assignment)

The feature is **Routes**. All four operations are connected to Cloud Firestore
(collection `routes`, one document per route).

| Operation | Where in the app | Code |
|-----------|------------------|------|
| Create | Draw (13) -> Next -> Add route details (14) -> Publish | `RouteActionsViewModel.create`, `FirestoreRouteRepository.create` |
| Read   | Route list (11), live updates | `routesStreamProvider`, `FirestoreRouteRepository.watchAll` |
| Update | Route list -> tap a route or menu -> Edit | `RouteActionsViewModel.update`, `FirestoreRouteRepository.update` |
| Delete | Route list -> menu -> Delete -> confirm | `RouteActionsViewModel.delete`, `FirestoreRouteRepository.delete` |

Validation: `lib/core/utils/validators.dart` (name 3 to 60 characters, optional
code, fare more than 0 up to 500, at least 2 map points). The form shows the
message under each field, and the ViewModel checks again before saving.
Error handling: repository errors (no internet, no permission, not found,
timeout) become clear messages shown in a snackbar or on the list screen.

### Firebase setup for this feature

1. Create the Firebase project and Firestore database (see the earlier steps).
2. In the project folder run `flutterfire configure`. This replaces the
   placeholder `lib/firebase_options.dart`.
3. In the Firebase console open Firestore Database, then the Rules tab, paste
   the content of `firestore.rules`, and press Publish.
4. Run `flutter pub get`, then `flutter test`, then `flutter run -d chrome`.

If Firebase is not connected, the app still opens with temporary storage and the
route list shows a red warning with the reason.
