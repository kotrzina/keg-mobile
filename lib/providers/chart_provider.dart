import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../models/chart_model.dart';
import '../services/api_service.dart';

enum ChartInterval {
  session('ted'),
  hours3('3h'),
  hours12('12h'),
  day1('1d'),
  days3('3d'),
  week1('1w'),
  weeks2('2w');

  final String value;
  const ChartInterval(this.value);

  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case ChartInterval.session:
        return l10n.chartIntervalSession;
      case ChartInterval.hours3:
        return l10n.chartInterval3h;
      case ChartInterval.hours12:
        return l10n.chartInterval12h;
      case ChartInterval.day1:
        return l10n.chartInterval1d;
      case ChartInterval.days3:
        return l10n.chartInterval3d;
      case ChartInterval.week1:
        return l10n.chartInterval1w;
      case ChartInterval.weeks2:
        return l10n.chartInterval2w;
    }
  }
}

final chartIntervalProvider = StateProvider<ChartInterval>((ref) {
  return ChartInterval.session;
});

final chartProvider =
    AutoDisposeAsyncNotifierProvider<ChartNotifier, List<ChartDataPoint>>(
  ChartNotifier.new,
);

class ChartNotifier extends AutoDisposeAsyncNotifier<List<ChartDataPoint>> {
  final _apiService = ApiService();

  @override
  Future<List<ChartDataPoint>> build() async {
    final interval = ref.watch(chartIntervalProvider);
    return _apiService.fetchChart(
      metric: 'scale_beers_left',
      interval: interval.value,
    );
  }

  Future<void> refresh() async {
    final interval = ref.read(chartIntervalProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _apiService.fetchChart(
        metric: 'scale_beers_left',
        interval: interval.value,
      ),
    );
  }
}
