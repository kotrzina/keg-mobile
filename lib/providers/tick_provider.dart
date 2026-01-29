import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Emits a tick every second for synchronized UI updates
final tickProvider = StreamProvider<int>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (count) => count);
});
