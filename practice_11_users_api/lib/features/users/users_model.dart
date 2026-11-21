import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool saving = false;

  Future<void> load() async {
    if (loading) return;

    loading = true;
    error = null;
    notifyListeners();

    try {
      items = await _repo.getAll();
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<User?> create(User draft) async {
    if (saving) return null;

    saving = true;
    notifyListeners();

    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
      error = null;
      notifyListeners();
      return created;
    } on ApiException catch (exception) {
      error = exception;
      notifyListeners();
      return null;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
