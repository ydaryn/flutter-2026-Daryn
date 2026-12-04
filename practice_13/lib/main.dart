import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
// demo mode: uncomment this import together with the Fake line below
// import 'features/users/fake_user_repository.dart';

/// Composition root: the ONLY place that names concrete classes.
/// Read top-down: storage → ApiClient → repository → models → widgets.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // storage
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatar = await prefs.getString('avatarPath');
  final store = SecureStore();
  final token = await store.readToken();

  // data layer
  final api = ApiClient(store: store);
  final UserRepository repo = HttpUserRepository(api, FileUsersCache());
  // final UserRepository repo = FakeUserRepository(delay: const Duration(milliseconds: 300));

  runApp(MultiProvider(
    providers: [
      Provider<UserRepository>.value(value: repo),
      ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark, city, avatar)),
      ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
    ],
    child: const App(),
  ));
}
