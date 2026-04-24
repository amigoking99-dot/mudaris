// lib/state/providers.dart
//
// Central Riverpod provider graph. Keeping services here (rather than
// scattered across screens) makes testing trivial: override a provider in a
// ProviderScope and the whole app uses the mock.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/session_repository.dart';
import '../services/export/export_service.dart';
import '../services/ocr/ocr_service.dart';
import '../services/ocr/question_parser.dart';
import '../services/stt/stt_service.dart';
import '../services/stt/voice_command_dispatcher.dart';
import '../services/tts/tts_service.dart';

/// Set to `true` during UI development on a desktop host or emulator without
/// a camera/mic — the app will use MockOcrService and skip real mic capture.
final useMockServicesProvider = StateProvider<bool>((_) => false);

final ocrServiceProvider = Provider<OcrService>((ref) {
  final useMock = ref.watch(useMockServicesProvider);
  final service = useMock ? MockOcrService() : MlKitOcrService();
  ref.onDispose(service.dispose);
  return service;
});

final questionParserProvider = Provider<QuestionParser>((_) => QuestionParser());

final ttsServiceProvider = Provider<TtsService>((ref) {
  final svc = TtsService();
  // Fire-and-forget init; callers should await `.init()` via an async provider
  // if they depend on it being ready.
  svc.init();
  ref.onDispose(svc.dispose);
  return svc;
});

final sttServiceProvider = Provider<SttService>((ref) {
  final svc = SttService();
  ref.onDispose(svc.dispose);
  return svc;
});

final voiceCommandDispatcherProvider =
    Provider<VoiceCommandDispatcher>((_) => VoiceCommandDispatcher());

final sessionRepositoryProvider =
    Provider<SessionRepository>((_) => SessionRepository());

final exportServiceProvider = Provider<ExportService>((_) => ExportService());
