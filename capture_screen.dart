// lib/ui/screens/capture_screen.dart

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' as intl;

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/logger.dart';
import '../../data/models/models.dart';
import '../../services/ocr/ocr_service.dart';
import '../../services/ocr/question_parser.dart';
import '../../state/providers.dart';
import '../../state/session_notifier.dart';
import '../widgets/accessible_widgets.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  bool _processing = false;
  String? _statusMsg;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: AppStrings.captureTitle,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.captureTip,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSizes.s5),
            LargeActionButton(
              icon: Icons.camera_alt,
              label: AppStrings.captureCamera,
              onPressed: _processing ? () {} : () => _pick(ImageSource.camera),
            ),
            const SizedBox(height: AppSizes.s3),
            LargeActionButton(
              icon: Icons.photo_library,
              label: AppStrings.captureGallery,
              isPrimary: false,
              onPressed: _processing ? () {} : () => _pick(ImageSource.gallery),
            ),
            const SizedBox(height: AppSizes.s3),
            LargeActionButton(
              icon: Icons.picture_as_pdf,
              label: AppStrings.captureFile,
              isPrimary: false,
              onPressed: _processing ? () {} : _pickFile,
            ),
            const Spacer(),
            if (_processing)
              const Center(child: CircularProgressIndicator())
            else if (_statusMsg != null)
              Center(
                child: Text(
                  _statusMsg!,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: AppSizes.s4),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2400,
      );
      if (xfile == null) return;
      await _runOcrAndCreateSession(File(xfile.path));
    } catch (e, st) {
      appLogger.e('Pick failed', error: e, stackTrace: st);
      setState(() => _statusMsg = AppStrings.errGeneric);
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result == null || result.files.single.path == null) return;
    // NOTE: for MVP we treat any uploaded file as an image. PDF support
    // requires an additional rasterization step (e.g., pdfx package) — see
    // roadmap. For now, if the file is a PDF, we warn the user.
    final path = result.files.single.path!;
    if (path.toLowerCase().endsWith('.pdf')) {
      setState(() => _statusMsg =
          'معالجة ملفات PDF متعددة الصفحات ستتوفر في الإصدار القادم. يرجى استخدام صورة.');
      return;
    }
    await _runOcrAndCreateSession(File(path));
  }

  Future<void> _runOcrAndCreateSession(File image) async {
    setState(() {
      _processing = true;
      _statusMsg = 'جاري استخراج النص…';
    });

    final ocr = ref.read(ocrServiceProvider);
    final parser = ref.read(questionParserProvider);

    try {
      final ocrResult = await ocr.recognizeImage(image);
      if (ocrResult.isEmpty) {
        setState(() {
          _processing = false;
          _statusMsg = AppStrings.errOcrFailed;
        });
        return;
      }

      final parsed = parser.parseFromText(ocrResult.rawFullText);
      if (parsed.isEmpty) {
        setState(() {
          _processing = false;
          _statusMsg = AppStrings.ocrNoQuestions;
        });
        return;
      }

      final questions = <Question>[
        for (var i = 0; i < parsed.length; i++)
          Question.create(
            index: i + 1,
            rawText: parsed[i].rawText,
            displayText: parsed[i].displayText,
            ocrConfidence: parsed[i].confidence,
            type: parsed[i].type,
            needsReview: parsed[i].needsReview,
          ),
      ];

      final now = intl.DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
      await ref.read(sessionNotifierProvider.notifier).createFromParsed(
        title: 'جلسة $now',
        questions: questions,
        imagePaths: [image.path],
      );

      if (mounted) context.push(AppRoutes.ocrReview);
    } catch (e, st) {
      appLogger.e('OCR pipeline failed', error: e, stackTrace: st);
      if (mounted) {
        setState(() {
          _processing = false;
          _statusMsg = AppStrings.errOcrFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }
}
