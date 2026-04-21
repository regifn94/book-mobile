import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) async =>
      _storage.write(key: AppConstants.tokenKey, value: token);

  Future<String?> getToken() async => _storage.read(key: AppConstants.tokenKey);

  Future<void> clearToken() async =>
      _storage.delete(key: AppConstants.tokenKey);

  Future<bool> isLoggedIn() async => (await getToken()) != null;

  Map<String, String> _authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.registerEndpoint}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
      }),
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.loginEndpoint}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['status'] == true) {
      final token = data['payload']['accessToken'];
      await saveToken(token);
    }
    return data;
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.meEndpoint}'),
      headers: _authHeaders(token ?? ''),
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse(
        '${AppConstants.baseUrl}${AppConstants.changePasswordEndpoint}',
      ),
      headers: _authHeaders(token ?? ''),
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      }),
    );
    return jsonDecode(res.body);
  }

  Future<void> logout() async {
    final token = await getToken();
    try {
      await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.logoutEndpoint}'),
        headers: _authHeaders(token ?? ''),
      );
    } catch (_) {}
    await clearToken();
  }
}
