// lib/core/constants/app_strings.dart
//
// All user-facing Arabic strings live here. Keeping them centralized makes it
// trivial to (a) audit for consistency, (b) migrate to ARB / intl later, and
// (c) translate to additional Arabic dialects or English without hunting
// through widgets.

class AppStrings {
  AppStrings._();

  // --- App ---
  static const String appName = 'مُدَرِّس';
  static const String appTagline = 'مساعدك الذكي للامتحانات';

  // --- Welcome ---
  static const String welcomeTitle = 'مرحباً بك في مُدَرِّس';
  static const String welcomeBody =
      'تطبيق مخصص للطلاب ذوي الإعاقة البصرية والحركية. '
      'يقرأ لك أسئلة الامتحان بصوت واضح، ويسجل إجاباتك عن طريق الصوت.';
  static const String welcomeStart = 'ابدأ';
  static const String welcomeSkip = 'تخطي';

  // --- Home ---
  static const String homeTitle = 'الرئيسية';
  static const String homeQuickSession = 'جلسة سريعة (التقاط)';
  static const String homeFileSession = 'جلسة من ملف';
  static const String homeRecent = 'الجلسات الأخيرة';
  static const String homeNoSessions = 'لا توجد جلسات سابقة';
  static const String homeSettings = 'الإعدادات';

  // --- Capture ---
  static const String captureTitle = 'التقاط ورقة الأسئلة';
  static const String captureCamera = 'الكاميرا';
  static const String captureGallery = 'من المعرض';
  static const String captureFile = 'ملف PDF';
  static const String captureTip =
      'ضع الورقة على سطح مستوٍ بإضاءة جيدة، ثم اضغط الزر الكبير أسفل الشاشة.';
  static const String captureRetry = 'إعادة الالتقاط';
  static const String captureContinue = 'متابعة';

  // --- OCR Review ---
  static const String ocrReviewTitle = 'مراجعة الأسئلة المستخرجة';
  static const String ocrLowConfidence = 'جودة منخفضة';
  static const String ocrProceed = 'بدء القراءة';
  static const String ocrEdit = 'تعديل النص';
  static const String ocrNoQuestions =
      'لم أتمكن من التعرف على أي أسئلة. جرب إعادة الالتقاط بإضاءة أفضل.';

  // --- Reader ---
  static const String readerTitle = 'قراءة الأسئلة';
  static const String readerQuestionNumber = 'السؤال رقم';
  static const String readerPlay = 'تشغيل';
  static const String readerPause = 'إيقاف مؤقت';
  static const String readerRepeat = 'إعادة';
  static const String readerNext = 'السؤال التالي';
  static const String readerPrev = 'السؤال السابق';
  static const String readerStartAnswer = 'ابدأ الإجابة';
  static const String readerStopAnswer = 'توقف';
  static const String readerSaveAnswer = 'احفظ الإجابة';
  static const String readerListening = 'أستمع إليك الآن…';
  static const String readerSpeaking = 'جاري القراءة…';
  static const String readerAnswerSaved = 'تم حفظ الإجابة';

  // --- Answers Review ---
  static const String answersTitle = 'مراجعة الإجابات';
  static const String answersEmpty = 'لم تُسجّل إجابات بعد';
  static const String answersEdit = 'تعديل';
  static const String answersListen = 'استمع';
  static const String answersDelete = 'حذف';
  static const String answersDeleteConfirm = 'هل تريد حذف هذه الإجابة؟';
  static const String answersYes = 'نعم';
  static const String answersNo = 'لا';

  // --- Export ---
  static const String exportTitle = 'تصدير الإجابات';
  static const String exportAsPdf = 'تصدير كملف PDF';
  static const String exportAsTxt = 'تصدير كملف نصي';
  static const String exportShare = 'مشاركة';
  static const String exportDone = 'تم التصدير بنجاح';

  // --- Settings ---
  static const String settingsTitle = 'الإعدادات';
  static const String settingsDisplay = 'العرض';
  static const String settingsFontSize = 'حجم الخط';
  static const String settingsHighContrast = 'تباين عالٍ';
  static const String settingsDarkMode = 'الوضع الداكن';
  static const String settingsSpeech = 'الصوت';
  static const String settingsTtsSpeed = 'سرعة القراءة';
  static const String settingsTtsVoice = 'صوت القارئ';
  static const String settingsSttLocale = 'لغة الإدخال الصوتي';
  static const String settingsPrivacy = 'الخصوصية';
  static const String settingsClearData = 'حذف جميع الجلسات';
  static const String settingsAbout = 'عن التطبيق';

  // --- Voice commands (matched against STT output) ---
  // Each list is a set of synonyms accepted for a single intent.
  static const List<String> cmdStartAnswer = [
    'ابدأ الإجابة', 'ابدأ الاجابة', 'ابدا الإجابة', 'ابدا الاجابة',
    'سجل الإجابة', 'سجل الاجابة', 'ابدأ التسجيل',
  ];
  static const List<String> cmdStop = ['توقف', 'اوقف', 'قف', 'إيقاف'];
  static const List<String> cmdSaveAnswer = [
    'احفظ الإجابة', 'احفظ الاجابة', 'حفظ', 'احفظ',
  ];
  static const List<String> cmdDeleteLast = [
    'امسح آخر جملة', 'امسح اخر جملة', 'احذف الأخيرة', 'احذف الاخيرة',
  ];
  static const List<String> cmdRepeat = [
    'أعد قراءة السؤال', 'اعد قراءة السؤال', 'أعد', 'اعد', 'كرر',
  ];
  static const List<String> cmdNext = [
    'السؤال التالي', 'التالي', 'السؤال القادم',
  ];
  static const List<String> cmdPrev = [
    'السؤال السابق', 'السابق', 'رجوع',
  ];

  // --- Punctuation voice tokens (replaced inside dictated text) ---
  static const Map<String, String> punctuationMap = {
    'نقطة': '.',
    'فاصلة': '،',
    'فاصلة منقوطة': '؛',
    'نقطتان': ':',
    'علامة استفهام': '؟',
    'علامة تعجب': '!',
    'سطر جديد': '\n',
    'فقرة جديدة': '\n\n',
    'شرطة': '-',
    'قوس مفتوح': '(',
    'قوس مغلق': ')',
  };

  // --- Errors ---
  static const String errOcrFailed =
      'لم أتمكن من قراءة الصورة. جرب إعادة الالتقاط بإضاءة أفضل وبدون اهتزاز.';
  static const String errNoMic = 'التطبيق يحتاج إلى إذن استخدام المايكروفون.';
  static const String errNoCamera = 'التطبيق يحتاج إلى إذن استخدام الكاميرا.';
  static const String errTtsUnavailable =
      'محرك القراءة الصوتية غير متوفر على هذا الجهاز.';
  static const String errSttUnavailable =
      'التعرف على الصوت غير متوفر على هذا الجهاز.';
  static const String errGeneric = 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  // --- Accessibility announcements ---
  static const String a11yOpenedReader =
      'شاشة قارئ الأسئلة. اضغط زر التشغيل أو قل "ابدأ".';
  static const String a11yListeningStarted = 'بدأ التسجيل';
  static const String a11yListeningStopped = 'توقف التسجيل';
  static const String a11yAnswerSaved = 'تم الحفظ';
}
