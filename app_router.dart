// lib/core/router/app_router.dart

import 'package:go_router/go_router.dart';

import '../../ui/screens/answers_review_screen.dart';
import '../../ui/screens/capture_screen.dart';
import '../../ui/screens/export_screen.dart';
import '../../ui/screens/home_screen.dart';
import '../../ui/screens/ocr_review_screen.dart';
import '../../ui/screens/reader_screen.dart';
import '../../ui/screens/settings_screen.dart';
import '../../ui/screens/welcome_screen.dart';

class AppRoutes {
  static const welcome = '/welcome';
  static const home = '/';
  static const capture = '/capture';
  static const ocrReview = '/ocr-review';
  static const reader = '/reader';
  static const answers = '/answers';
  static const export_ = '/export';
  static const settings = '/settings';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(path: AppRoutes.welcome,   builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: AppRoutes.home,      builder: (_, __) => const HomeScreen()),
    GoRoute(path: AppRoutes.capture,   builder: (_, __) => const CaptureScreen()),
    GoRoute(path: AppRoutes.ocrReview, builder: (_, __) => const OcrReviewScreen()),
    GoRoute(path: AppRoutes.reader,    builder: (_, __) => const ReaderScreen()),
    GoRoute(path: AppRoutes.answers,   builder: (_, __) => const AnswersReviewScreen()),
    GoRoute(path: AppRoutes.export_,   builder: (_, __) => const ExportScreen()),
    GoRoute(path: AppRoutes.settings,  builder: (_, __) => const SettingsScreen()),
  ],
);
