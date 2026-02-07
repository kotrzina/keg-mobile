import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/calendar_model.dart';
import '../services/calendar_service.dart';
import 'dashboard_provider.dart';

final calendarServiceProvider = Provider<CalendarService>(
  (ref) => CalendarService(),
);

final calendarProvider =
    AutoDisposeAsyncNotifierProvider<CalendarNotifier, List<CalendarEvent>>(
  CalendarNotifier.new,
);

class CalendarNotifier extends AutoDisposeAsyncNotifier<List<CalendarEvent>> {
  DateTime? _lastFetch;
  List<CalendarEvent>? _cachedEvents;
  static const _cacheDuration = Duration(minutes: 5);

  @override
  Future<List<CalendarEvent>> build() async {
    // Refresh when dashboard refreshes
    ref.listen(dashboardProvider, (_, _) => refresh());
    return _fetchWithCache();
  }

  Future<List<CalendarEvent>> _fetchWithCache() async {
    if (_cachedEvents != null &&
        _lastFetch != null &&
        DateTime.now().difference(_lastFetch!) < _cacheDuration) {
      return _cachedEvents!;
    }

    final service = ref.read(calendarServiceProvider);
    _cachedEvents = await service.fetchEvents();
    _lastFetch = DateTime.now();
    return _cachedEvents!;
  }

  Future<void> refresh() async {
    _lastFetch = null;
    state = const AsyncLoading<List<CalendarEvent>>().copyWithPrevious(state);
    state = await AsyncValue.guard(_fetchWithCache);
  }
}
