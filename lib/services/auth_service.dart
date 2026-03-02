import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/auth_user.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({
    required this.baseUrl,
    FlutterSecureStorage? storage,
    http.Client? httpClient,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final FlutterSecureStorage _storage;
  final http.Client _httpClient;

  static const String _tokenKey = 'auth_token';

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/auth/login');

    http.Response response;
    try {
      response = await _httpClient.post(
        uri,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(<String, String>{
          'email': email,
          'password': password,
          'device_name': 'flutter',
        }),
      );
    } on http.ClientException {
      throw const AuthException('Falha de rede ao iniciar sessao.');
    }

    if (response.statusCode == 200) {
      final data = _decodeObject(response.body);
      final token = data['token']?.toString();
      final rawUser = data['user'];
      if (token == null || token.isEmpty || rawUser is! Map) {
        throw const AuthException('Resposta invalida no login.');
      }

      await _storage.write(key: _tokenKey, value: token);
      return AuthUser.fromJson(Map<String, dynamic>.from(rawUser));
    }

    if (response.statusCode == 401) {
      throw const AuthException(
        'Credenciais invalidas.',
        statusCode: 401,
      );
    }

    if (response.statusCode == 403) {
      throw const AuthException(
        'Conta desativada.',
        statusCode: 403,
      );
    }

    throw AuthException(
      'Erro inesperado ao iniciar sessao (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Future<AuthUser?> getCurrentUser() async {
    final token = await readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    final uri = Uri.parse('$baseUrl/auth/me');

    http.Response response;
    try {
      response = await _httpClient.get(
        uri,
        headers: <String, String>{
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    } on http.ClientException {
      throw const AuthException('Falha de rede ao validar sessao.');
    }

    if (response.statusCode == 200) {
      final data = _decodeObject(response.body);
      final rawUser = data['user'] ?? data;
      if (rawUser is! Map) {
        throw const AuthException('Resposta invalida no /auth/me.');
      }
      return AuthUser.fromJson(Map<String, dynamic>.from(rawUser));
    }

    if (response.statusCode == 401) {
      await clearToken();
      return null;
    }

    throw AuthException(
      'Erro ao validar sessao (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Future<void> logout() async {
    final token = await readToken();
    if (token != null && token.isNotEmpty) {
      final uri = Uri.parse('$baseUrl/auth/logout');
      try {
        final response = await _httpClient.post(
          uri,
          headers: <String, String>{
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (response.statusCode >= 500) {
          throw AuthException(
            'Erro no logout (${response.statusCode}).',
            statusCode: response.statusCode,
          );
        }
      } on http.ClientException {
        throw const AuthException('Falha de rede ao terminar sessao.');
      } finally {
        await clearToken();
      }
      return;
    }

    await clearToken();
  }

  Future<String?> readToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<void> clearToken() {
    return _storage.delete(key: _tokenKey);
  }

  Map<String, dynamic> _decodeObject(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    throw const AuthException('Resposta invalida do servidor.');
  }
}
