import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../shared/models/tarot_models.dart';

/// API result of register/login: a user and a token.
class AuthResult {
  final UserModel user;
  final String token;
  const AuthResult(this.user, this.token);
}

/// Talks to /auth endpoints.
class AuthRepository {
  final Dio _dio;
  AuthRepository(this._dio);

  Future<AuthResult> register(String email, String password, String name) =>
      _post('/auth/register', {
        'email': email,
        'password': password,
        'name': name,
      });

  Future<AuthResult> login(String email, String password) =>
      _post('/auth/login', {'email': email, 'password': password});

  Future<AuthResult> _post(String path, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post(path, data: body);
      final data = res.data['data'] as Map<String, dynamic>;
      return AuthResult(
        UserModel.fromJson(data['user'] as Map<String, dynamic>),
        data['token'] as String,
      );
    } catch (e) {
      throw Failure.fromDio(e);
    }
  }
}
