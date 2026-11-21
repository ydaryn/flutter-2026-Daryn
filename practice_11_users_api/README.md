# Practice 11 — A Real Server

Flutter implementation of the lab using JSONPlaceholder.

## Included
- `User`, `Address`, `Geo` models with `fromJson()` / `toJson()`
- Nested JSON parsing, `double.parse()` for geo coordinates, nullable website, phone normalization
- Injected `http.Client`, `Uri.https`, 10-second timeout and typed API exceptions
- `UserRepository` with `getAll`, `getById`, and `create`
- `UsersModel` (`ChangeNotifier`) and Provider-based UI
- Exhaustive switch over the sealed `ApiException` hierarchy
- User list, detail screen, pull-to-refresh, Retry, and New user form
- Unit test for JSON round-trip and phone normalization

## Run

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

The app loads the ten JSONPlaceholder users. Use the add icon to open the New user form. JSONPlaceholder simulates creation and returns a generated ID; it does not persist the new user on its server.

## Network tests still requiring your device

1. Turn on airplane mode and pull to refresh. The Offline view should appear quickly.
2. Connect to Wi-Fi with no internet and pull to refresh. The Offline view should appear after the 10-second timeout.
3. Open Flutter DevTools → Network and save `screenshot_timeout.png` and `screenshot_200.png`.
4. Record the actual timings in `NOTES.md`.

Screenshots and timings are not included because they must be captured from a real app/device session.

## Architecture

`Screen → UsersModel → UserRepository → ApiClient → JSONPlaceholder`

Only `ApiClient` and `UserRepository` import `package:http`. The UI and model never receive an `http.Response`, status code, or raw JSON map.
