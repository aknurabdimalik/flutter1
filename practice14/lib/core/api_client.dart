import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}

class ApiClient {
  ApiClient(this._client, {required this.host});

  final http.Client _client;
  final String host;

  static const _timeout = Duration(seconds: 10);

  Uri _uri(String path) {
    final isLocal = host.startsWith('10.0.2.2') ||
        host.startsWith('localhost') ||
        host.startsWith('127.0.0.1') ||
        host.startsWith('192.168.');
    final scheme = (isLocal && !kReleaseMode) ? 'http' : 'https';
    return Uri.parse('$scheme://$host$path');
  }

  Future<dynamic> getJson(String path) async {
    final response = await _client.get(_uri(path),
        headers: const {'Accept': 'application/json'}).timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiException('HTTP ${response.statusCode} for $path');
    }
    return jsonDecode(response.body);
  }
}
