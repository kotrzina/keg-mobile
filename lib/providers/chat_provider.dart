import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../services/api_service.dart';
import 'dashboard_provider.dart';
import 'auth_provider.dart';

final chatMessagesProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier(ref);
});

final chatLoadingProvider = StateProvider<bool>((ref) => false);

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final Ref _ref;

  ChatNotifier(this._ref) : super([]);

  Future<void> sendMessage(String text) async {
    final authToken = _ref.read(authTokenProvider);
    if (authToken == null || authToken.isEmpty) {
      throw ApiException('Authentication required. Please set your auth token.');
    }

    final userMessage = ChatMessage.user(text);
    state = [...state, userMessage];

    _ref.read(chatLoadingProvider.notifier).state = true;

    try {
      final apiService = _ref.read(apiServiceProvider);
      final response = await apiService.sendChatMessage(
        messages: state,
        authToken: authToken,
      );
      state = [...state, response];
    } catch (e) {
      state = state.where((m) => m != userMessage).toList();
      rethrow;
    } finally {
      _ref.read(chatLoadingProvider.notifier).state = false;
    }
  }

  void clearChat() {
    state = [];
  }
}
