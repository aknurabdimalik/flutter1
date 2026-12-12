# INTERVIEW — Practice 15

Every answer is three sentences: **definition · where it is in my code · one level deeper**, then stop.
The code is in my Lab 2 / final project repository [meal_planner](https://github.com/aknurabdimalik/meal_planner); paths are from `lib/`.

> ★ = took more than 40 seconds or started with "it depends" in the pair practice. Rehearse it again.

---

## Twenty questions

### 1. StatelessWidget vs StatefulWidget
A StatelessWidget only draws what its constructor gives it; a StatefulWidget has a separate `State` object that lives across rebuilds and can call `setState`. `MealTile` is stateless, while `PlanFormScreen` (`features/plan/plan_form_screen.dart`) is stateful because it owns three `TextEditingController`s and the `_saving` flag. Deeper: the widget object is recreated on every rebuild but the State is kept, which is why controllers live in the State, not in the widget.

### 2. What is BuildContext?
BuildContext is the widget's position in the tree, and a widget uses it to find things above it. In `catalogue_screen.dart`, `context.watch<CatalogueNotifier>()` walks up the tree to the `MultiProvider` in `main.dart`. Deeper: a context that is above a provider cannot see it — that is why `MultiProvider` wraps the whole `MealPlannerApp`, and why a dialog gets its own `dialogContext` in `plan_tile.dart`.

### 3. The State lifecycle: initState, build, dispose
`initState` runs once when the State is created, `build` runs on every rebuild, and `dispose` runs once when the State leaves the tree. `PlanFormScreen` disposes its three controllers in `dispose()`, and `CatalogueNotifier.dispose()` cancels the debounce `Timer`. Deeper: `initState` runs during the first build, so in `shopping_screen.dart` I start loading inside `addPostFrameCallback` — calling `notifyListeners` directly in `initState` throws "setState() called during build".

### 4. What does setState do, and when not to use it?
`setState` marks this State dirty so its `build` runs again on the next frame. I use it only for local screen state: the selected tab index in `home_shell.dart` and `_saving` in `plan_form_screen.dart`. Deeper: data that several screens share — the plan list and the badge count — lives in `PlanNotifier`, because `setState` cannot reach another screen and throws if called after `dispose` (hence the `if (!mounted) return;` checks).

### 5. Why `const` constructors?
A `const` widget is created once at compile time and is the same object on every rebuild, so Flutter can skip rebuilding it. My shared views `LoadingView`, and the icons and `SizedBox`es in my screens are `const`, and `flutter analyze` with `flutter_lints` reminds me where one is missing. Deeper: `Env.useFakes` comes from `bool.fromEnvironment`, which is a compile-time constant, so the choice between fake and real repositories in `main.dart` is fixed when the app is built.

### 6. When do you need a Key?
A Key tells Flutter which old element belongs to which new widget, or lets me reach a widget's State from outside. I use `GlobalKey<FormState>` in `plan_form_screen.dart` and `login_screen.dart` to call `validate()`, and a `GlobalKey<NavigatorState>` in `main.dart` to open the login screen without a context. Deeper: my list tiles are stateless, so I do not need `ValueKey`s there; if the tiles kept their own state, reordering without keys would move the state to the wrong item.

### 7. Future, async and await
A `Future` is a value that arrives later, and `await` pauses the async function — not the UI — until it arrives. `PlanNotifier.load()` awaits `_repository.getAll()`, which awaits `ApiClient.get()`. Deeper: an error inside a future is thrown at the `await`, which is why `load()` wraps it in `try / on ApiException` and turns the error into `PlanFailed`.

### 8. FutureBuilder — and why the future is a field
`FutureBuilder` rebuilds its child when a future completes, using a snapshot that is waiting, has data or has an error. In `about_screen.dart` the future is a field: `late final Future<PackageInfo> _info = PackageInfo.fromPlatform();`. Deeper: if the future were created inside `build`, every rebuild (for example a theme change) would start a new call and the version would flicker back to "…".

### 9. Future vs Stream
A Future delivers one value once; a Stream delivers many values over time. Every request in my app returns one response, so I use Futures, and `ChangeNotifier` is my "many updates" channel. Deeper: search is really a stream of keystrokes — I debounce it with a `Timer` in `CatalogueNotifier.searchAsYouType`, and `_requestId` makes sure a slow old answer never overwrites a newer one.

### 10. Provider: watch, read, select
`watch` subscribes the widget and rebuilds it on every `notifyListeners`; `read` takes the object once without subscribing; `select` subscribes to one value only. I `watch` in `build` (`catalogue_screen.dart`), `read` in callbacks like `onPressed: () => context.read<CatalogueNotifier>().retry()`, and `select` in `plan_badge_icon.dart` for the count. Deeper: `read` inside `build` would show stale data, and `select` means the badge does not rebuild when only a note in the plan changes.

### 11. ChangeNotifier and notifyListeners
A `ChangeNotifier` holds state and calls `notifyListeners()` to tell every watching widget to rebuild. I have one per feature — `CatalogueNotifier`, `PlanNotifier`, `ShoppingNotifier`, `AuthNotifier`, `SettingsNotifier` — and none of them imports `BuildContext`, `SnackBar` or `Navigator`. Deeper: calling `notifyListeners` after `dispose` throws, so each notifier keeps a `_disposed` flag and returns errors to the screen instead of showing them itself.

### 12. Navigation and passing data
Named routes are constants in `core/routes.dart`, and `onGenerateRoute` in `main.dart` turns a name and its `arguments` into a screen. The recipe goes to the detail screen as `arguments: meal`, and `Navigator.pushNamed<MealPlan>(...)` waits for the form, which returns the saved plan with `Navigator.pop(context, saved)`. Deeper: the login route is `'login'` without a slash, because an `initialRoute` starting with `/` makes Flutter stack the home screen under it, and the back arrow let you skip login.

### 13. HTTP requests and error handling
`ApiClient` (`core/api/api_client.dart`) builds `Uri.https`, adds the Bearer token, waits up to 10 seconds, and maps the result into one sealed `ApiException`. `SocketException` and `TimeoutException` become `NoConnectionException`; 401, 404, other 4xx and 5xx get their own classes; broken JSON becomes `BadResponseException`. Deeper: because the class is `sealed`, the `switch` in `error_view.dart` has no `default`, so adding a new error does not compile until every message is written.

### 14. JSON: int vs double
`jsonDecode` gives `int` for `2` and `double` for `2.0`, and a cast to the wrong one throws at runtime. In `meal_plan.dart` I read `servings` as `readField<num>(json, 'servings').toInt()`, and there is a test where the server sends `2.0`. Deeper: `idMeal` in TheMealDB looks like a number but is a string, so `readField<String>` turns a wrong type into a `FormatException` with the field name, which the repository turns into `BadResponseException`.

### 15. Null safety: `?`, `!`, `late`, `required`
`String?` means "may be null", `!` means "trust me, it is not null", `late` means "assigned later, before first use", and `required` forces a named argument. In `meal.dart` `source` and `thumb` are `String?`, `PlanFormScreen` uses `late final` controllers, and every model field is `required`. Deeper: I use no `!` at all — I copy a nullable field into a local variable (`final thumb = meal.thumb;`), and after the null check Dart promotes it to non-null.

### 16. Where to store data
Small settings go to `shared_preferences`, secrets to `flutter_secure_storage`, and larger data to a file in the documents directory. The token is in `FlutterSecureStore`, dark mode and the default search in `SettingsNotifier`, and the last recipe list and the profile photo in the documents folder (`file_json_cache.dart`, `savePhoto`). Deeper: nothing the user sees goes to the temporary directory, because Android may clear it — that is why the camera photo is copied out of it.

### 17. Forms and validation
A `Form` with a `GlobalKey<FormState>` runs every field's `validator` when I call `validate()`. In `plan_form_screen.dart` servings must be a number from 1 to 20, the date comes only from `showDatePicker`, and `autovalidateMode.onUserInteraction` shows errors under the field as the user types. Deeper: `PopScope` with `canPop: !_isDirty` asks before leaving a changed form, while Save uses `Navigator.pop` and closes without asking.

### 18. Testing: unit, widget, integration; fakes
A unit test checks plain Dart code, a widget test builds a screen in a fake environment, and an integration test drives the real app on a device. I have 65 tests: models (`meal_test.dart`), `ApiClient` with `MockClient` for 404/500/no internet, notifiers with fake repositories, and widget tests for the error state with Retry. Deeper: in widget tests time is fake, so I start loading with `unawaited(...)` and let `tester.pumpAndSettle()` advance the timers — an `await` there would hang.

### 19. Hot reload, hot restart; debug, profile, release
Hot reload injects changed code and keeps the state; hot restart restarts the app from `main` and loses the state; debug, profile and release are build modes from slow-with-tools to fast-and-final. The About screen shows the mode from `Env.buildMode`, and `ApiClient` logs requests only when `kDebugMode` is true. Deeper: my release build uses `--obfuscate --split-debug-info=symbols/<version>`, so a crash stack from a phone can only be read with the saved symbol files.

### 20. Permissions and plugins
A plugin is a Dart package with native Android/iOS code, and dangerous permissions like the camera must be declared and asked at runtime. In `settings_screen.dart` I ask `Permission.camera.request()` at the tap; `granted` opens the camera, `permanentlyDenied` shows my dialog with `openAppSettings()`, and everything else shows a message. Deeper: `permission_handler` needed `compileSdk = 37`, and `CAMERA` is declared in `AndroidManifest.xml` with a usage string in `Info.plist`.

---

## Checked against the slides

> Fill in after comparing with the lecture slides: which answers were wrong or vague.

- <…>

---

## Three stories

### A bug in five beats — the record that came back as "date 1"
**Symptom:** after I created a plan in Postman, my app showed "the server sent data I cannot read" instead of the list.
**Wrong first guess:** I thought my `MealPlan.fromJson` was broken.
**What found it:** I opened the raw `GET /plans` response — the record had `"mealId": "mealId 1"` and `"date": "date 1"`; the body type in Postman was JavaScript, not JSON, so MockAPI ignored my body and generated fake values.
**The fix:** I deleted the record, switched the body type to JSON and posted it again.
**The habit:** when the app shows bad data, I look at the raw response first, before I touch my code — and I was glad the app showed an error instead of crashing.

### A design decision — repositories behind interfaces, with fakes
Every resource has an `abstract interface class` with an `Http…` and a `Fake…` implementation, and only `main.dart` chooses between them; `ApiClient` takes an `http.Client` through its constructor. The alternative was to call the API straight from the screens — less code at first. It would have cost me every test with `MockClient`, the no-network demo with `USE_FAKES=true` for the defence, and the error states I can show on demand.

### One thing I would do differently
I would start in the first week and commit every day, not build the whole project in the last days — my commit history shows the burst. I would also write the fake repositories first and build every screen against them, then connect the real API; I lost time on Postman and MockAPI surprises while screens were not ready yet.
