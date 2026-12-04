# users_api — Practice 13: Where Things Go

The users app from Practices 11–12, restructured: feature-first folders, every repository
behind an interface with a real and a fake implementation, tests for every rule.

## Structure

```
lib/
  main.dart                      composition root: the only place that says HttpUserRepository(
  app.dart                       MaterialApp + theme + UsersModel provider
  core/
    api/api_client.dart          http.Client (injectable), host, _send, _check, _decode
    api/api_exception.dart       sealed ApiException hierarchy
    storage/token_store.dart     interface
    storage/secure_store.dart    TokenStore on flutter_secure_storage
    ui/show_message.dart  ui/nav_button.dart
  features/
    users/   user.dart  user_repository.dart  fake_user_repository.dart  users_cache.dart
             users_model.dart  users_screen.dart  user_detail_screen.dart  new_user_screen.dart
             widgets/  error_view  empty_view  offline_banner  users_header  filter_row
                       user_list  user_tile  info_tile  user_hero
    auth/    auth_model.dart  login_screen.dart
    settings/settings_model.dart  settings_screen.dart
    profile/ profile_screen.dart
test/
  features/users/  user_test  users_model_test  user_repository_test  users_screen_test
  fakes/           fake_user_repository (export)  memory_users_cache
  fixtures/        users_json.dart (real JSON of users 1 and 2)
tool/check_layers.sh             the layer rule, prints nothing when it holds
```

## Run

```bash
flutter pub get
flutter run            # the app
flutter test           # all tests, offline, a few seconds
./tool/check_layers.sh # prints nothing
```

**Demo mode (no network):** in `lib/main.dart` uncomment the `fake_user_repository.dart` import
and the `FakeUserRepository(...)` line, comment out the `HttpUserRepository` line.

## Quality checklist

<!-- Replace each block below with the REAL output from your machine. -->

```
$ flutter analyze
Analyzing users_api...
No issues found!

$ dart format .
Formatted 37 files (0 changed) in 0.xx seconds.

$ flutter test
00:0x +16: All tests passed!

$ ./tool/check_layers.sh
$
```
