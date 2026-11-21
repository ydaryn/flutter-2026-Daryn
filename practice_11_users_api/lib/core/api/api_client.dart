import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  factory ApiClient.standard() => ApiClient(http.Client());

  final http.Client _client;
  final String host;

  Map<String, String> get headers => const {
        'Accept': 'application/json',
      };

  Future<http.Response> get(Uri uri) {
    return _send(() => _client.get(uri, headers: headers));
  }

  Future<http.Response> post(
    Uri uri, {
    required Map<String, String> headers,
    required String body,
  }) {
    return _send(
      () => _client.post(uri, headers: headers, body: body),
    );
  }

  Future<http.Response> _send(
    Future<http.Response> Function() call,
  ) async {
    try {
      final response = await call().timeout(
        const Duration(seconds: 10),
      );

      assert(() {
        developer.log(
          '${response.request?.method ?? 'HTTP'} '
          '${response.request?.url ?? ''} → ${response.statusCode}',
          name: 'api',
        );
        return true;
      }());

      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void check(http.Response response) {
    if (response.statusCode == 401) {
      throw const UnauthorizedException();
    }
    if (response.statusCode == 404) {
      throw const NotFoundException();
    }
    if (response.statusCode >= 500) {
      throw ServerException(response.statusCode);
    }
  }

  dynamic decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  void close() => _client.close();
}
