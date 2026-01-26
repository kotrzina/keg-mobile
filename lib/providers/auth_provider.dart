import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

class AuthState {
  final String? token;
  final bool isValidated;

  const AuthState({this.token, this.isValidated = false});

  AuthState copyWith({String? token, bool? isValidated}) {
    return AuthState(
      token: token ?? this.token,
      isValidated: isValidated ?? this.isValidated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;

  AuthNotifier(this._apiService) : super(const AuthState());

  Future<bool> setAndValidateToken(String? token) async {
    if (token == null || token.isEmpty) {
      state = const AuthState();
      return false;
    }

    final isValid = await _apiService.checkPassword(token);
    state = AuthState(token: token, isValidated: isValid);
    return isValid;
  }

  void clearToken() {
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ApiService());
});

// Keep backwards compatibility
final authTokenProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).token;
});
