import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/providers.dart';
import '../../../services/storage_service.dart';
import '../../../shared/models/tarot_models.dart';
import '../data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);

/// Authentication state.
class AuthState {
  final bool initializing; // true until token restore completes
  final UserModel? user;
  final bool authenticated;

  const AuthState({
    this.initializing = true,
    this.user,
    this.authenticated = false,
  });

  AuthState copyWith({bool? initializing, UserModel? user, bool? authenticated}) =>
      AuthState(
        initializing: initializing ?? this.initializing,
        user: user ?? this.user,
        authenticated: authenticated ?? this.authenticated,
      );
}

/// Manages login/register/logout and exposes auth status for routing.
class AuthController extends Notifier<AuthState> {
  late final AuthRepository _repo;
  late final StorageService _storage;

  @override
  AuthState build() {
    _repo = ref.watch(authRepositoryProvider);
    _storage = ref.watch(storageProvider);
    _restore();
    return const AuthState();
  }

  Future<void> _restore() async {
    final token = await _storage.readToken();
    state = state.copyWith(
      initializing: false,
      authenticated: token != null && token.isNotEmpty,
    );
  }

  Future<void> register(String email, String password, String name) async {
    final res = await _repo.register(email, password, name);
    await _onAuthed(res);
  }

  Future<void> login(String email, String password) async {
    final res = await _repo.login(email, password);
    await _onAuthed(res);
  }

  Future<void> logout() async {
    await _storage.clearToken();
    state = const AuthState(initializing: false, authenticated: false);
  }

  Future<void> _onAuthed(AuthResult res) async {
    await _storage.writeToken(res.token);
    state = state.copyWith(
      initializing: false,
      user: res.user,
      authenticated: true,
    );
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
