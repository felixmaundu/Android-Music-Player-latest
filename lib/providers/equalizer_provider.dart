import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/equalizer_service.dart';

final equalizerServiceProvider = Provider<EqualizerService>((ref) {
  final service = EqualizerService();
  ref.onDispose(service.release);
  return service;
});
