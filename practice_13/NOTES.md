# Practice 13 — Notes

## Level 2 · Why the old model could not be tested

In Practice 12 `UsersModel` was created with `UserRepository.withClient(store)`, which built
`http.Client()` itself. To test "NoConnection sets error" I would have to write:

```dart
final model = UsersModel(UserRepository.withClient(store)); // real network inside
// ??? how do I make the network fail right now?
await model.load();
expect(model.error, isA<NoConnectionException>());
```

**The first line I cannot write is the arrange step: there is no way to make the real network
fail on cue from a test, because the model builds its own repository.**
With the interface injected it is one line: `UsersModel(FakeUserRepository(fail: true))`.

`grep -rn "HttpUserRepository(" lib/` prints two lines: the call in `lib/main.dart` (the only
place that *builds* it) and the constructor declaration itself in `user_repository.dart`.
Nobody else constructs it.

## Level 4 · Why widgets, not `_buildX()` methods

A widget class can be `const` (Flutter skips it when the parent rebuilds), has its own rebuild
scope, appears by name in DevTools and can be tested alone with `pumpWidget`.
A `_buildHeader()` method is just part of the parent's `build()`: it runs on every rebuild, is
invisible in DevTools and cannot be tested without the whole parent.

Extracted: `ErrorView`, `EmptyView`, `OfflineBanner`, `UsersHeader`, `FilterRow`, `UserTile`,
`UserList`, `InfoTile`, `UserHero` (`features/users/widgets/`), `NavButton` (`core/ui/`).

## Level 5 · The planted bug: `"lat": -37.3159`

**How it was planted:** in `FakeUserRepository.seed`, user 1:
`'geo': {'lat': -37.3159, 'lng': '81.1496'}` (a number instead of a String), then the demo line
in `main.dart` was switched on and the app run.

**The trace** (from the debug console; paste your own if the numbers differ):

```
E/flutter: Unhandled Exception: type 'double' is not a subtype of type 'String' in type cast   ← (1) MESSAGE
#0      new Geo.fromJson (package:users_api/features/users/user.dart:9:39)                     ← (2) MY FIRST FRAME
#1      new Address.fromJson (package:users_api/features/users/user.dart:39:14)
#2      new User.fromJson (package:users_api/features/users/user.dart:83:16)
#3      FakeUserRepository._all (package:users_api/features/users/fake_user_repository.dart:67:34)
#4      FakeUserRepository.getAll (package:users_api/features/users/fake_user_repository.dart:73:19)
<asynchronous suspension>                                                                      ← (3) THE PATH
#5      UsersModel.load (package:users_api/features/users/users_model.dart:45:22)
<asynchronous suspension>
```

1. **Message:** `type 'double' is not a subtype of type 'String' in type cast`: something
   claimed "this is a String" and got a double.
2. **My first frame:** `#0 Geo.fromJson`, `user.dart:9:39`, line 9, **column 39** = the `as`
   in `json['lat'] as String`. (Line 9 has only one cast; `double.parse` would have
   thrown a FormatException, not a TypeError.)
3. **The path:** `Geo.fromJson ← Address.fromJson ← User.fromJson ← FakeUserRepository.getAll`
   → `<asynchronous suspension>` (the `await _wait()` delay) → `UsersModel.load`.
   `load()` catches only `ApiException`; a `TypeError` is not one, so it escaped as an
   *Unhandled Exception* and the screen just showed an empty list.

**The data that went in:** field `address.geo.lat` of user 1 (Leanne Graham), value
`-37.3159` as a JSON number instead of the string `"-37.3159"`.

**Why #0 was the right place to throw and the wrong place to fix:**
`Geo.fromJson` is right to throw: the contract says `lat` is a String, and the data broke that
contract. The fix belongs one layer down, at the boundary: the repository turns any parse error
into `BadResponseException('users: …')`, so the model stores it as an `error` and the screen
shows "Invalid response" instead of crashing.

**Reproduced in tests:**
- `test/features/users/user_test.dart` → `Geo.fromJson({'lat': -37.3159, …})` throws `TypeError`.
- `test/features/users/user_repository_test.dart` → a MockClient returns the list with a number
  `lat` → `getAll()` throws `BadResponseException`. Green.

## Debugging ladder (every crash from now on)

message → my first frame (line **and column**) → the path → the data that went in →
a test that reproduces it → only then change code.
