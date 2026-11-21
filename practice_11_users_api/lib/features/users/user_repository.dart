import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    final uri = Uri.https(_api.host, '/users');
    final response = await _api.get(uri);
    _api.check(response);

    try {
      final decoded = _api.decode(response) as List<dynamic>;
      return [
        for (final item in decoded) User.fromJson(item as Map<String, dynamic>),
      ];
    } on ApiException {
      rethrow;
    } catch (error) {
      throw BadResponseException('users: $error');
    }
  }

  Future<User> getById(int id) async {
    final uri = Uri.https(_api.host, '/users/$id');
    final response = await _api.get(uri);
    _api.check(response);

    try {
      final decoded = _api.decode(response) as Map<String, dynamic>;
      return User.fromJson(decoded);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw BadResponseException('users/$id: $error');
    }
  }

  Future<User> create(User draft) async {
    final uri = Uri.https(_api.host, '/users');
    final response = await _api.post(
      uri,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(draft.toJson()),
    );
    _api.check(response);

    if (response.statusCode != 201) {
      throw BadResponseException(
        'Expected 201 Created, received ${response.statusCode}',
      );
    }

    try {
      final decoded = _api.decode(response) as Map<String, dynamic>;
      return User.fromJson(decoded);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw BadResponseException('create user: $error');
    }
  }
}
