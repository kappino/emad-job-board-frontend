import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiException implements Exception {
  final int statusCode; // 0 = errore di rete / timeout
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

const String _networkError =
    'Impossibile contattare il server. Controlla la connessione e l\'indirizzo API.';

class ApiClient {
  final http.Client _client = http.Client();

  /// Bearer token corrente (null = candidato non autenticato).
  String? token;

  /// Callback invocata su 401 quando una sessione aziendale risulta scaduta/revocata.
  void Function()? onUnauthorized;

  Future<dynamic> get(String path) => _sendJson('GET', path);

  Future<dynamic> post(String path, {Object? body}) =>
      _sendJson('POST', path, body: body);

  Future<dynamic> _sendJson(String method, String path, {Object? body}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final req = http.Request(method, uri);
    req.headers['Accept'] = 'application/json';
    if (token != null) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      req.headers['Content-Type'] = 'application/json; charset=utf-8';
      req.body = jsonEncode(body);
    }

    final res = await _execute(req);
    return _decodeJsonOrThrow(res);
  }

  /// Invia una richiesta multipart/form-data (usata per R6: candidatura + CV PDF).
  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required String filePath,
    required String fileName,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final req = http.MultipartRequest('POST', uri);
    req.headers['Accept'] = 'application/json';
    if (token != null) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.fields.addAll(fields);
    req.files.add(
      await http.MultipartFile.fromPath(
        fileField,
        filePath,
        filename: fileName,
      ),
    );

    final res = await _execute(req);
    return _decodeJsonOrThrow(res);
  }

  /// Scarica byte binari autenticati (usato per R7: apertura CV PDF protetto da Bearer).
  Future<Uint8List> getBytes(String path) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final req = http.Request('GET', uri);
    if (token != null) {
      req.headers['Authorization'] = 'Bearer $token';
    }

    final res = await _execute(req);
    if (res.statusCode >= 400) {
      _throwApiError(res);
    }
    return res.bodyBytes;
  }

  Future<http.Response> _execute(http.BaseRequest req) async {
    try {
      final streamed = await _client.send(req).timeout(ApiConfig.timeout);
      return await http.Response.fromStream(streamed)
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException(0, _networkError);
    } on SocketException {
      throw const ApiException(0, _networkError);
    } on http.ClientException {
      throw const ApiException(0, _networkError);
    }
  }

  dynamic _decodeJsonOrThrow(http.Response res) {
    if (res.statusCode >= 400) {
      _throwApiError(res);
    }
    if (res.statusCode == 204 || res.bodyBytes.isEmpty) {
      return null;
    }
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    return jsonDecode(text);
  }

  Never _throwApiError(http.Response res) {
    var message = 'Errore del server (${res.statusCode})';
    if (res.bodyBytes.isNotEmpty) {
      try {
        final data = jsonDecode(
          utf8.decode(res.bodyBytes, allowMalformed: true),
        );
        if (data is Map && data['detail'] is String) {
          message = data['detail'] as String;
        }
      } catch (_) {}
    }
    if (res.statusCode == 401 && token != null) {
      onUnauthorized?.call();
    }
    throw ApiException(res.statusCode, message);
  }
}
