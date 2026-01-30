import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/dashboard_model.dart';
import '../models/chat_model.dart';
import '../models/chart_model.dart';

class ApiService {
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://your-server.example.com',
  );
  static const String _dashboardUrl = '$_baseUrl/api/scale/dashboard';
  static const String _chatUrl = '$_baseUrl/api/ai/chat';
  static const String _checkPasswordUrl = '$_baseUrl/api/check/password';
  static const String _chartUrl = '$_baseUrl/api/scale/chart';
  static const String _warehouseUrl = '$_baseUrl/api/scale/warehouse';
  static const String _activeKegUrl = '$_baseUrl/api/pub/active_keg';
  static const String _paymentQrUrl = '$_baseUrl/api/payment/qr';
  static const String _bankRefreshUrl = '$_baseUrl/api/bank/refresh';
  static const String _deviceRenameUrl = '$_baseUrl/api/device/rename';
  static const String _devicePresenceUrl = '$_baseUrl/api/device/presence';

  Future<DashboardData> fetchDashboard({String? authToken}) async {
    try {
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = authToken;
      }

      final response = await http.get(Uri.parse(_dashboardUrl), headers: headers);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return DashboardData.fromJson(json);
      } else {
        throw ApiException(
          'Failed to load dashboard data',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  /// Returns status code on success, null on network error
  Future<int?> checkPassword(String password) async {
    try {
      final response = await http.get(
        Uri.parse(_checkPasswordUrl),
        headers: {'Authorization': password},
      );
      return response.statusCode;
    } catch (e) {
      return null;
    }
  }

  Future<ChatMessage> sendChatMessage({
    required List<ChatMessage> messages,
    required String authToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_chatUrl),
        headers: {
          'Authorization': authToken,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(messages.map((m) => m.toJson()).toList()),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final text = (json['text'] as String).replaceAll('<br/>', '\n');
        return ChatMessage.bot(text);
      } else {
        throw ApiException(
          'Failed to get AI response',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<List<ChartDataPoint>> fetchChart({
    String metric = 'scale_beers_left',
    String interval = 'ted',
  }) async {
    try {
      final uri = Uri.parse(_chartUrl).replace(queryParameters: {
        'metric': metric,
        'interval': interval,
      });

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as List<dynamic>;
        return json
            .map((item) => ChartDataPoint.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
          'Failed to load chart data',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<void> updateWarehouse({
    required int keg,
    required bool increment,
    required String authToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_warehouseUrl),
        headers: {
          'Authorization': authToken,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'keg': keg,
          'way': increment ? 'up' : 'down',
        }),
      );

      if (response.statusCode != 200) {
        throw ApiException(
          'Failed to update warehouse',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<void> setActiveKeg({
    required int keg,
    required String authToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_activeKegUrl),
        headers: {
          'Authorization': authToken,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'keg': keg}),
      );

      if (response.statusCode != 200) {
        throw ApiException(
          'Failed to set active keg',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<Uint8List> fetchPaymentQR({
    required String authToken,
    int? amount,
  }) async {
    try {
      final queryParams = <String, String>{
        'auth': authToken,
      };
      if (amount != null) {
        queryParams['amount'] = amount.toString();
      }
      final uri = Uri.parse(_paymentQrUrl).replace(queryParameters: queryParams);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw ApiException(
          'Failed to fetch payment QR',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<void> refreshBank({
    required String authToken,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(_bankRefreshUrl),
        headers: {
          'Authorization': authToken,
        },
      );

      if (response.statusCode != 204) {
        throw ApiException(
          'Failed to refresh bank data',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<void> renameDevice({
    required String identityAddress,
    required String deviceName,
    required String authToken,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(_deviceRenameUrl),
        headers: {
          'Authorization': authToken,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'identity_address': identityAddress,
          'device_name': deviceName,
        }),
      );

      if (response.statusCode != 204) {
        throw ApiException(
          'Failed to rename device',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<void> announcePresence({
    required String deviceId,
    required int rssi,
    String? nickname,
    required String authToken,
  }) async {
    try {
      final payload = <String, dynamic>{
        'device_id': deviceId,
        'rssi': rssi,
      };
      if (nickname != null && nickname.isNotEmpty) {
        payload['nickname'] = nickname;
      }

      final response = await http.post(
        Uri.parse(_devicePresenceUrl),
        headers: {
          'Authorization': authToken,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException(
          'Failed to announce presence',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
