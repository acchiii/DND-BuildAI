import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  const ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() => message;
}

class ApiService {
  static const String baseURL = 'https://dnd-buildai-api.ethiodeploy.app/api';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<String?> getToken() => _storage.read(key: 'auth_token');

  static Future<Map<String, String>> headers({
    bool auth = false,
    bool json = true,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (json) headers['Content-Type'] = 'application/json';
    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Uri uri(String path, [Map<String, dynamic>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseURL$normalized');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        for (final e in query.entries)
          if (e.value != null) e.key: e.value.toString(),
      },
    );
  }

  static Map<String, dynamic>? decodeBody(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is List) return {'data': decoded};
      return {'value': decoded};
    } catch (_) {
      return null;
    }
  }

  static String messageFrom(Map<String, dynamic>? data, String fallback) {
    final message = data?['message'];
    if (message is String && message.trim().isNotEmpty) return message.trim();
    final errors = data?['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty && value.first is String) {
          return value.first as String;
        }
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return fallback;
  }

  static Map<String, dynamic>? errorMapFrom(Map<String, dynamic>? data) {
    final errors = data?['errors'];
    if (errors is Map) {
      return errors.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  static String? errorDetailsFrom(Map<String, dynamic>? data) {
    final error = data?['error'];
    if (error is String && error.trim().isNotEmpty) return error.trim();
    if (error is Map) {
      final message = error['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  static bool isSuccess(http.Response response, Map<String, dynamic>? data) {
    if (response.statusCode < 200 || response.statusCode >= 300) return false;
    final status = data?['status'];
    if (status is int) return status >= 200 && status < 300;
    return true;
  }

  static Map<String, dynamic> unwrapData(Map<String, dynamic>? data) {
    if (data == null) return <String, dynamic>{};
    final inner = data['data'];
    if (inner is Map<String, dynamic>) return inner;
    return data;
  }

  static List<dynamic> unwrapList(Map<String, dynamic>? data) {
    if (data == null) return const [];
    final inner = data['data'];
    if (inner is List) return inner;
    if (inner is Map) {
      final nested = inner['data'];
      if (nested is List) return nested;
    }
    if (data['data'] == null && data['items'] is List) {
      return data['items'] as List;
    }
    return const [];
  }

  static Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = false,
  }) async {
    final response = await http.get(
      uri(path, query),
      headers: await headers(auth: auth),
    );
    final data = decodeBody(response);
    if (!isSuccess(response, data)) {
      throw ApiException(
        messageFrom(data, 'Request failed.'),
        statusCode: response.statusCode,
        errors: errorMapFrom(data),
      );
    }
    return data ?? <String, dynamic>{};
  }

  static Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    bool auth = false,
  }) async {
    final response = await http.post(
      uri(path),
      headers: await headers(auth: auth),
      body: body == null ? null : jsonEncode(body),
    );
    final data = decodeBody(response);
    if (!isSuccess(response, data)) {
      throw ApiException(
        messageFrom(data, 'Request failed.'),
        statusCode: response.statusCode,
        errors: errorMapFrom(data),
      );
    }
    return data ?? <String, dynamic>{};
  }

  static Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
    bool auth = false,
  }) async {
    final response = await http.put(
      uri(path),
      headers: await headers(auth: auth),
      body: body == null ? null : jsonEncode(body),
    );
    final data = decodeBody(response);
    if (!isSuccess(response, data)) {
      throw ApiException(
        messageFrom(data, 'Request failed.'),
        statusCode: response.statusCode,
        errors: errorMapFrom(data),
      );
    }
    return data ?? <String, dynamic>{};
  }

  static Future<Map<String, dynamic>> delete(
    String path, {
    Object? body,
    bool auth = false,
  }) async {
    final request = http.Request('DELETE', uri(path));
    request.headers.addAll(await headers(auth: auth));
    if (body != null) request.body = jsonEncode(body);
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final data = decodeBody(response);
    if (!isSuccess(response, data)) {
      throw ApiException(
        messageFrom(data, 'Request failed.'),
        statusCode: response.statusCode,
        errors: errorMapFrom(data),
      );
    }
    return data ?? <String, dynamic>{};
  }

  static Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    String? fileField,
    String? filePath,
    Uint8List? fileBytes,
    String? filename,
    bool auth = false,
    Duration timeout = const Duration(minutes: 4),
  }) async {
    final request = http.MultipartRequest('POST', uri(path));
    request.headers.addAll(await headers(auth: auth, json: false));
    request.fields.addAll(fields);
    if (fileField != null && (filePath != null || fileBytes != null)) {
      if (fileBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            fileField,
            fileBytes,
            filename: filename ?? 'upload.jpg',
          ),
        );
      } else if (filePath != null) {
        request.files.add(
          await http.MultipartFile.fromPath(fileField, filePath),
        );
      }
    }
    final streamed = await request.send().timeout(timeout);
    final response = await http.Response.fromStream(streamed).timeout(timeout);
    final data = decodeBody(response);
    if (!isSuccess(response, data)) {
      final message = messageFrom(data, 'Upload failed.');
      final errorDetails = errorDetailsFrom(data);
      throw ApiException(
        errorDetails == null || errorDetails == message
            ? message
            : '$message\n$errorDetails',
        statusCode: response.statusCode,
        errors: errorMapFrom(data),
      );
    }
    return data ?? <String, dynamic>{};
  }
}
