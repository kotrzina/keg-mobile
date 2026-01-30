import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dashboard_model.dart';
import '../services/api_service.dart';
import 'app_lifecycle_provider.dart';
import 'auth_provider.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// Tracks when dashboard data was last successfully fetched
final lastFetchTimeProvider = StateProvider<DateTime?>((ref) => null);

final dashboardProvider =
    AutoDisposeAsyncNotifierProvider<DashboardNotifier, DashboardData>(
  DashboardNotifier.new,
);

class DashboardNotifier extends AutoDisposeAsyncNotifier<DashboardData> {
  Timer? _refreshTimer;

  @override
  Future<DashboardData> build() async {
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    // Watch app lifecycle and restart/stop timer accordingly
    ref.listen<AppLifecycleState>(appLifecycleProvider, (previous, next) {
      if (next == AppLifecycleState.resumed) {
        _startAutoRefresh();
        refresh();
      } else {
        _refreshTimer?.cancel();
      }
    });

    // Watch auth state - triggers rebuild when auth changes
    // This ensures dashboard refreshes after saved token is loaded on startup
    ref.watch(authProvider);

    _startAutoRefresh();
    return _fetchData();
  }

  Future<DashboardData> _fetchData() async {
    final apiService = ref.read(apiServiceProvider);
    final authToken = ref.read(authTokenProvider);
    final data = await apiService.fetchDashboard(authToken: authToken);
    ref.read(lastFetchTimeProvider.notifier).state = DateTime.now();
    return data;
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      refresh();
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading<DashboardData>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _fetchData());
  }

  Future<void> updateWarehouse({
    required int keg,
    required bool increment,
  }) async {
    final authToken = ref.read(authTokenProvider);
    if (authToken == null || authToken.isEmpty) {
      throw ApiException('Authentication required');
    }

    final apiService = ref.read(apiServiceProvider);
    await apiService.updateWarehouse(
      keg: keg,
      increment: increment,
      authToken: authToken,
    );

    await refresh();
  }

  Future<void> setActiveKeg({required int keg}) async {
    final authToken = ref.read(authTokenProvider);
    if (authToken == null || authToken.isEmpty) {
      throw ApiException('Authentication required');
    }

    final apiService = ref.read(apiServiceProvider);
    await apiService.setActiveKeg(
      keg: keg,
      authToken: authToken,
    );

    await refresh();
  }

  Future<void> renameDevice({
    required String identityAddress,
    required String deviceName,
  }) async {
    final authToken = ref.read(authTokenProvider);
    if (authToken == null || authToken.isEmpty) {
      throw ApiException('Authentication required');
    }

    final apiService = ref.read(apiServiceProvider);
    await apiService.renameDevice(
      identityAddress: identityAddress,
      deviceName: deviceName,
      authToken: authToken,
    );

    await refresh();
  }
}
