# Practice 15 — Interview Day · INTERVIEW.md

Every answer follows the same shape: **definition · where it lives in my code · one level deeper**, then stop.
File paths point into `Wishly_lab02/lib/` unless written otherwise.

How to use this file:
- **★** in the heading = took more than 40 seconds or started with "it depends" in the pair practice. Rehearse those again tomorrow.
- **Slides check** = after writing without slides, I compared with the lecture: `ok`, `vague` or `wrong` + what was missing.

---

## Part 1 · Twenty questions in three sentences

### 1. StatelessWidget vs StatefulWidget ☐★
A StatelessWidget is described fully by its constructor arguments, and a StatefulWidget keeps a separate `State` object that survives rebuilds and can call `setState`.
In my code `ProductCard` is stateless, while `CatalogueScreen` is stateful because it owns a `TextEditingController` and a debounce `Timer` (`features/catalogue/screens/catalogue_screen.dart`).
The widget itself is still immutable and is thrown away on every rebuild; only the `State` lives on, which is why controllers go in the State, not in the widget.
> Slides check: ⟨ok / vague / wrong⟩

### 2. What is BuildContext? ☐★
A BuildContext is the widget's position in the element tree, its handle for looking things up above it.
I use it for `context.watch<CatalogueNotifier>()`, `Theme.of(context)` and `Navigator.pushNamed(context, …)` in `catalogue_screen.dart`.
Lookups go *up* the tree, so a provider placed below `MaterialApp`'s route would not be found by another route; that is why all providers sit above `App` in `main.dart`.
> Slides check: ⟨ ⟩

### 3. The State lifecycle: initState, build, dispose ☐★
`initState` runs once when the State is inserted, `build` runs on every rebuild, and `dispose` runs once when the State leaves the tree forever.
`CatalogueScreen` starts the first load in `initState`, and `dispose` cancels the debounce timer and disposes the `_search` controller.
`build` can run sixty times a second, so nothing expensive or side-effecting goes there: no requests, no controllers, no `Future`s created.
> Slides check: ⟨ ⟩

### 4. Why `const` constructors? ☐★
A `const` widget is created once at compile time and reused, so Flutter can skip rebuilding it.
Models such as `Product` have `const` constructors and are `@immutable` (`features/catalogue/models/product.dart`); views like `LoadingView` are created with `const`.
When the framework sees the same identical instance in the next build, it skips the whole subtree; `flutter_lints` (`prefer_const_constructors`) points out where I forgot it.
> Slides check: ⟨ ⟩

### 5. Keys — when do you need one? ☐★
A Key tells Flutter which element belongs to which widget when widgets of the same type move, are added or are removed in a list.
In the wishlist I use `ValueKey(wish.id)` on the swipe-to-delete `Dismissible` (`features/wishlist/screens/wishlist_screen.dart`), which requires a unique key.
Without a key, deleting row 2 makes Flutter reuse row 2's State for what used to be row 3, so a checkbox or text field can "jump" to the wrong item.
> Slides check: ⟨ ⟩

### 6. Hot reload vs hot restart ☐★
Hot reload injects the changed code and rebuilds while keeping the State, and hot restart re-runs `main()` from scratch and loses all State.
After editing a widget's `build` I hot-reload; after changing `main.dart` (which repository gets created) or a `--dart-define`, I need a restart or even a new `flutter run`.
Hot reload does not re-run `initState` or `main`, so "my change does nothing" after editing them is expected behaviour, not a bug.
> Slides check: ⟨ ⟩

### 7. Future vs Stream, async/await ☐★
A Future is one value (or one error) that arrives later, and a Stream is a sequence of values over time.
Every repository method returns a `Future` (`ProductRepository.search`), and `await` in `CatalogueNotifier.load()` pauses that method without blocking the UI thread.
An `await` gives control back to the event loop, so anything can happen in between: the user leaves the screen or types again, which is why I check `mounted` and the `_ticket` after it.
> Slides check: ⟨ ⟩

### 8. Why is the Future a field and not created in build? ☐★
`FutureBuilder` needs the same Future across rebuilds, so it must be created once (in `initState` or in a model), not inside `build`.
I avoided `FutureBuilder` entirely: `CatalogueNotifier.load()` owns loading / error / items, and the screen only reads those fields.
If the Future is created in `build`, every rebuild (keyboard opening, theme change) sends a new request and the spinner never ends.
> Slides check: ⟨ ⟩

### 9. setState vs ChangeNotifier + provider ☐★
`setState` is local state for one widget, and a `ChangeNotifier` provided above the tree is state shared by several screens.
The wishlist is a `WishlistNotifier` because the catalogue badge, the product detail button and the wishlist screen all need it; the search text field stays local.
The model knows nothing about `BuildContext`, so I test it with plain `test()` and a fake repository (`test/features/catalogue/state/catalogue_notifier_test.dart`).
> Slides check: ⟨ ⟩

### 10. watch / read / select ☐★
`watch` subscribes the widget and is used in `build`; `read` takes the value once without subscribing and is used in callbacks; `select` subscribes to one derived value.
`catalogue_screen.dart` watches the notifier in `build` and calls `context.read<CatalogueNotifier>().search(text)` in `_submit`, the debounce callback; `app.dart` uses `select((s) => s.dark)` for the theme.
`watch` in a callback throws an assertion, and `read` in `build` gives a screen that never updates, because nothing subscribed it.
> Slides check: ⟨ ⟩

### 11. `mounted` and setState after dispose ☐★
`mounted` is true while the State is in the tree, and after `dispose` calling `setState` throws.
`ProductDetailScreen._refresh()` does `if (!mounted) return;` after the `await`, so leaving the screen during the request is safe (`product_detail_screen.dart`).
The notifier has no `mounted`, so `CatalogueNotifier` overrides `notifyListeners()` with a `_disposed` flag instead.
> Slides check: ⟨ ⟩

### 12. Navigation and returning a value ☐★
`Navigator.push` puts a route on the stack and returns a `Future` that completes with the value given to `pop`.
The wish form is opened with `pushNamed<Wish>(context, Routes.wishForm, …)` and returns the saved `Wish`, or `null` if the user backed out (`product_detail_screen.dart`, `_addToWishlist`).
The caller must handle both `null` and `!mounted` after the await, and named routes are listed in one place, `core/ui/routes.dart`.
> Slides check: ⟨ ⟩

### 13. How do you make an HTTP request safely? ☐★
I build the URL with `Uri.https(host, path, query)`, send it with `package:http`, and turn every failure into a typed exception.
All of it is in `core/api/api_client.dart`: 10 s `.timeout`, `SocketException`/`TimeoutException` → `NoConnectionException`, 401/404/4xx/5xx → their own subclasses, bad JSON → `BadResponseException`.
`ApiException` is sealed, so `describe_error.dart` has a `switch` without `default`, and a new error type does not compile until every screen handles it.
> Slides check: ⟨ ⟩

### 14. JSON int vs double ☐★
`jsonDecode` returns `10` as an `int` and `10.5` as a `double`, so the same field can arrive as either type.
That is why every model reads numbers as `json.read<num>('price').toDouble()` (`features/catalogue/models/product.dart`, `core/json_read.dart`).
`json['price'] as double` passes every test with `10.5` and crashes in production on the first product that costs exactly `10`; the test "a number sent as int still becomes a double" guards it.
> Slides check: ⟨ ⟩

### 15. Immutable models, copyWith, == ☐★
An immutable model has only `final` fields, and you "change" it by making a new copy with `copyWith`.
`Product` and `Wish` are `@immutable` with `const` constructors and `copyWith` (`features/wishlist/models/wish.dart`).
A new object makes `notifyListeners` honest and `select` reliable: if I mutated the old list in place, `select` would compare the same object with itself and never rebuild.
> Slides check: ⟨ ⟩

### 16. Null safety: `?`, `!`, `late`, `??` ☐★
`String?` means the value may be null, and the compiler forces me to handle it before use; `!` is my promise that it is not null, and it crashes if I am wrong.
`Product.brand` is `String?` because some dummyjson products have no brand, read with `json.read<String?>('brand')`; there is no `!` on JSON values anywhere.
`late` moves the check to runtime ("LateInitializationError"), so I use it only for things set in `initState`; for JSON, a missing field becomes a `FieldTypeError` with the field name.
> Slides check: ⟨ ⟩

### 17. shared_preferences vs secure storage vs files ☐★
shared_preferences is plain key-value for small non-secret settings, flutter_secure_storage encrypts with Keychain/Keystore, and files are for data.
Theme and default category are in `SettingsNotifier` (shared_preferences), the token is in `core/storage/secure_store.dart`, and the offline catalogue is a JSON file in `getApplicationDocumentsDirectory()` (`product_cache.dart`).
shared_preferences is an open XML/plist on the device, so a token there is readable on a rooted phone; and nothing goes to the temp directory, because the OS may clear it.
> Slides check: ⟨ ⟩

### 18. Repository pattern and dependency injection ☐★
A repository is an interface that hides where the data comes from, and the notifier receives it through its constructor instead of creating it.
`ProductRepository` has `HttpProductRepository` and `FakeProductRepository`; `main.dart` is the only file that names them and picks one by `Env.useFakes`.
That gives three things for one design: the defence runs with no network, tests are offline and deterministic, and a fake can fail on demand (`failWith = ServerException(500)`).
> Slides check: ⟨ ⟩

### 19. Unit vs widget vs integration test ☐★
A unit test checks a function or class with no UI, a widget test pumps widgets in a fake environment, and an integration test runs the real app on a device.
I have unit tests for models, `ApiClient` with `MockClient` and notifiers, plus widget tests such as "offline → error view with Retry; Retry → the list" (`test/features/catalogue/screens/catalogue_screen_test.dart`), 51 in total.
Widget tests do not wait for real time: `pump()` moves one frame and `pumpAndSettle()` waits for animations, and a test that never settles usually means an endless spinner.
> Slides check: ⟨ ⟩

### 20. Debug vs release, and what goes into a release build ☐★
Debug runs JIT with asserts and hot reload, profile is AOT with performance tools, and release is AOT, optimised, without asserts or debug logs.
My release is `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=… --dart-define-from-file=env/prod.json`, signed with an upload key that is gitignored; the version `1.0.1+2` lives only in `pubspec.yaml`.
`+2` (versionCode) must grow on every upload or the store rejects the build, and `--dart-define` values are compiled in, so changing the environment needs a new build.
> Slides check: ⟨ ⟩

---

## Part 2 · Three stories (one minute each)

### A bug — the int that was not a double

1. **Symptom.** The catalogue showed the red error view on some searches, but not on others, with `type 'int' is not a subtype of type 'double'` in the console.
2. **Wrong first guess.** I thought the server or my network was broken, because the same screen worked a minute earlier with a different query. I retried and checked the URL in Postman: status 200, valid JSON.
3. **What found it.** Reading the stack trace from the bottom up to the first frame in *my* package: `Product.fromJson`, the `price` line. In Postman that product had `"price": 10`, while the others had `9.99`.
4. **The fix.** `json['price'] as double` → `json.read<num>('price').toDouble()`, the same for every number field. I also made `json.read` throw an error that names the field, so the next one says `field "price" expected num, got String`.
5. **The habit.** I read the first stack frame from my own code before guessing, and every number-parsing test has one case where the number is sent as an int.

> ⟨Replace any detail that did not happen exactly like this, it has to be my real story. Timed: __ s⟩

### A design decision — repositories behind an interface, chosen in `main.dart`

- **What I chose.** Screens and notifiers depend on `ProductRepository`, an interface. `main.dart` creates `HttpProductRepository` or `FakeProductRepository` depending on `USE_FAKES`.
- **The alternative.** Calling `http.get` straight from the screen, or from the notifier. Fewer files, and it works on day one.
- **What it would have cost.** No defence without network, because the defence machine is offline. No tests without real HTTP, and no way to make the server fail on demand to show the error view. The token and timeout logic copied into every screen.
- **The price I paid.** An extra interface and a fake per resource, plus discipline: `tool/check_layers.sh` checks that `package:http` is imported only in `core/api/`.

> ⟨Timed: __ s⟩

### One thing I would do differently in Lab 2

I would write the fake repository first and build every screen against it, and commit after each feature instead of once at the end.
We started from the real API, so the first screens were shaped around dummyjson's quirks, and the fakes came later as a copy of whatever the server happened to return. The whole lab also landed as one commit, "lab2 new", so the history tells a reviewer nothing about how the app was built.
Next project: fakes and the four list states on day one, one commit per finished requirement, with a message that says which one.

> ⟨Timed: __ s · told to the group: yes/no, which story⟩

---

## Part 3 · Recording (five answers on the phone)

| # | Question | Seconds | What I would change |
|---|---|---|---|
| 1 | ⟨number⟩ | ⟨ ⟩ | ⟨ ⟩ |
| 2 | | | |
| 3 | | | |
| 4 | | | |
| 5 | | | |

**The two things I change next time:** ⟨e.g. "I start with 'so, basically'", "answer 13 turned into a paragraph"⟩
