import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

const _tokenKey = 'auth_token';

class AuthState {
  final String? token;
  final bool isValidated;
  final bool isLoading;

  const AuthState({this.token, this.isValidated = false, this.isLoading = false});

  AuthState copyWith({String? token, bool? isValidated, bool? isLoading}) {
    return AuthState(
      token: token ?? this.token,
      isValidated: isValidated ?? this.isValidated,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;

  AuthNotifier(this._apiService) : super(const AuthState(isLoading: true)) {
    _loadSavedToken();
  }

  Future<void> _loadSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);

    if (savedToken != null && savedToken.isNotEmpty) {
      final isValid = await _apiService.checkPassword(savedToken);
      if (isValid) {
        state = AuthState(token: savedToken, isValidated: true);
        return;
      } else {
        await prefs.remove(_tokenKey);
      }
    }
    state = const AuthState();
  }

  Future<bool> setAndValidateToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _clearSavedToken();
      state = const AuthState();
      return false;
    }

    final isValid = await _apiService.checkPassword(token);
    if (isValid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    }
    state = AuthState(token: token, isValidated: isValid);
    return isValid;
  }

  Future<void> clearToken() async {
    await _clearSavedToken();
    state = const AuthState();
  }

  Future<void> _clearSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ApiService());
});

// Keep backwards compatibility
final authTokenProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).token;
});
