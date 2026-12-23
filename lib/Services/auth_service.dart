import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? contactNumber,
  }) async {
    try {
      final data = await ApiService.post('/register', body: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'contact_number': contactNumber,
        'role': 'client',
      });
      return {'success': true, 'data': data};
    } on ApiException catch (e) {
      return {'success': false, 'message': e.message, 'errors': e.errors};
    } catch (e) {
      return {'success': false, 'message': 'Unable to create account: $e'};
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final data = await ApiService.post('/login', body: {
        'email': email,
        'password': password,
      });

      final token = data['token'];
      if (token is! String || token.isEmpty) {
        return {
          'success': false,
          'message': 'Login response did not contain an authentication token.',
        };
      }

      final user = _extractUser(data);
      await _storage.write(key: _tokenKey, value: token);
      if (user != null) {
        await _storage.write(key: _userKey, value: jsonEncode(user));
      }

      return {
        'success': true,
        'data': data,
        'user': user,
        'token': token,
        'role': roleFrom(data),
        'displayName': displayNameFrom(data),
        'userId': userIdFrom(data),
      };
    } on ApiException catch (e) {
      return {'success': false, 'message': e.message, 'errors': e.errors};
    } catch (e) {
      return {'success': false, 'message': 'Unable to sign in: $e'};
    }
  }

  static Future<bool> logout() async {
    try {
      await ApiService.post('/logout', auth: true);
    } catch (_) {
      // Clear local session even if server-side revoke fails.
    }
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
    return true;
  }

  static Future<Map<String, dynamic>?> getUser({bool refresh = false}) async {
    if (!refresh) {
      final cached = await getCachedUser();
      if (cached != null) return cached;
    }

    final token = await getToken();
    if (token == null || token.isEmpty) return null;

    try {
      final data = await ApiService.get('/user', auth: true);
      final user = _extractUser(data);
      if (user != null) {
        await _storage.write(key: _userKey, value: jsonEncode(user));
      }
      return user;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getCachedUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getToken() async => _storage.read(key: _tokenKey);

  static Future<int?> getUserId() async {
    final user = await getUser();
    return _asInt(user?['user_id'] ?? user?['id']);
  }

  static Future<void> saveSession({String? token, Map<String, dynamic>? user}) async {
    if (token != null) await _storage.write(key: _tokenKey, value: token);
    if (user != null) await _storage.write(key: _userKey, value: jsonEncode(user));
  }

  static Map<String, dynamic>? _extractUser(Map<String, dynamic> data) {
    // /login and /register return {data: <user>, token: ...}
    // /user returns {user: <user>}
    if (data.containsKey('user_id') || (data.containsKey('email') && data.containsKey('role'))) {
      // Already a user map.
      // But avoid mis-detecting wrapper maps that also have these keys.
      if (!data.containsKey('token') && !data.containsKey('data')) return data;
    }
    final direct = data['user'];
    if (direct is Map<String, dynamic>) return direct;
    final nested = data['data'];
    if (nested is Map<String, dynamic>) {
      final nestedUser = nested['user'];
      if (nestedUser is Map<String, dynamic>) return nestedUser;
      if (nested.containsKey('user_id') || nested.containsKey('email') || nested.containsKey('role')) {
        return nested;
      }
    }
    if (data.containsKey('user_id') || data.containsKey('role')) return data;
    return null;
  }

  static String? roleFrom(Object? responseData) {
    final user = responseData is Map<String, dynamic> ? _extractUser(responseData) : null;
    final role = user?['role'] ?? (responseData is Map<String, dynamic> ? responseData['role'] : null);
    if (role is String && role.trim().isNotEmpty) return role.trim().toLowerCase();
    return null;
  }

  static int? userIdFrom(Object? responseData) {
    final user = responseData is Map<String, dynamic> ? _extractUser(responseData) : null;
    return _asInt(user?['user_id'] ?? user?['id']);
  }

  static String? displayNameFrom(Object? responseData) {
    final user = responseData is Map<String, dynamic> ? _extractUser(responseData) : null;
    final source = user ?? (responseData is Map<String, dynamic> ? responseData : null);
    if (source == null) return null;
    for (final key in ['name', 'full_name', 'display_name']) {
      final value = source[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    final parts = [source['first_name'], source['last_name']]
        .whereType<String>()
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isNotEmpty) return parts.join(' ');
    final email = source['email'];
    if (email is String && email.contains('@')) return email.split('@').first;
    return null;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
