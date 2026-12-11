import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  final savedLocale = await StorageService().loadLocale();
  runApp(SceneClipApp(initialLocaleCode: savedLocale ?? 'ar'));
}

class AppLocale {
  static const ar = Locale('ar');
  static const en = Locale('en');
}

class L10n {
  final String code;
  const L10n(this.code);
  bool get isAr => code == 'ar';

  static L10n of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_L10nScope>();
    return L10n(scope?.locale.languageCode ?? 'ar');
  }

  String t(String key) {
    final map = isAr ? _ar : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const _ar = {
    'app_title': 'سين كليب',
    'library': 'المشاريع',
    'new_project': 'مشروع جديد',
    'import_txt': 'استيراد ملف .txt',
    'paste_script': 'ألصق النص هنا...',
    'project_name': 'اسم المشروع',
    'create': 'إنشاء',
    'cancel': 'إلغاء',
    'save': 'حفظ',
    'scenes': 'المشاهد',
    'no_projects': 'لا توجد مشاريع بعد. أنشئ مشروعًا أو استورد نصًا.',
    'script': 'النص',
    'split_scenes': 'تقسيم إلى مشاهد',
    'auto_split_hint': 'يتم التقسيم تلقائيًا حسب السطر الفارغ.',
    'scene': 'مشهد',
    'narration': 'النص الصوتي',
    'caption': 'الشرح / الكابتشن',
    'visual_prompt': 'وصف المشهد البصري',
    'merge_next': 'دمج مع التالي',
    'split_here': 'تقسيم',
    'delete': 'حذف',
    'timeline': 'الخط الزمني',
    'generate': 'توليد (تجريبي)',
    'generating': 'جارٍ التوليد...',
    'done': 'اكتمل',
    'failed': 'فشل',
    'resume': 'استئناف',
    'mock_note': 'وضع تجريبي: لا خدمات ذكاء اصطناعي حقيقية بعد. يتم عرض عينة.',
    'settings': 'الإعدادات',
    'language': 'اللغة',
    'arabic': 'العربية',
    'english': 'الإنجليزية',
    'huawei_guide': 'دليل بطارية هواوي',
    'huawei_steps': 'لضمان عمل الإشعارات واستكمال المهام على أجهزة هواوي:\n\n1. افتح الإعدادات > البطارية > تشغيل التطبيقات.\n2. ابحث عن SceneClip.\n3. اختر "إدارة يدويًا".\n4. فعّل: التشغيل التلقائي، التشغيل الثانوي، التشغيل في الخلفية.\n\nملاحظة: قد تختلف الأسماء قليلًا حسب إصدار EMUI.',
    'job_done_title': 'اكتمل التوليد',
    'job_done_body': 'انتهى التوليد التجريبي لمشروعك.',
    'job_interrupted': 'تمت مقاطعة المهمة. يمكنك الاستئناف.',
    'no_scenes': 'لا توجد مشاهد. اكتب نصًا ثم اضغط "تقسيم إلى مشاهد".',
    'export_note': 'يتم حفظ المشاريع والمشاهد محليًا على جهازك.',
    'reorder_hint': 'اسحب لإعادة الترتيب',
    'untitled': 'مشروع بدون اسم',
    'confirm_delete': 'حذف هذا المشروع؟',
    'yes': 'نعم',
    'no': 'لا',
    'sample_result': 'نتيجة العينة',
    'scene_count': 'عدد المشاهد',
  };

  static const _en = {
    'app_title': 'SceneClip',
    'library': 'Projects',
    'new_project': 'New project',
    'import_txt': 'Import .txt file',
    'paste_script': 'Paste script here...',
    'project_name': 'Project name',
    'create': 'Create',
    'cancel': 'Cancel',
    'save': 'Save',
    'scenes': 'Scenes',
    'no_projects': 'No projects yet. Create one or import a script.',
    'script': 'Script',
    'split_scenes': 'Split into scenes',
    'auto_split_hint': 'Splits automatically by blank line.',
    'scene': 'Scene',
    'narration': 'Narration text',
    'caption': 'Caption',
    'visual_prompt': 'Visual prompt',
    'merge_next': 'Merge with next',
    'split_here': 'Split',
    'delete': 'Delete',
    'timeline': 'Timeline',
    'generate': 'Generate (mock)',
    'generating': 'Generating...',
    'done': 'Done',
    'failed': 'Failed',
    'resume': 'Resume',
    'mock_note': 'Mock mode: no real AI services yet. A sample is shown.',
    'settings': 'Settings',
    'language': 'Language',
    'arabic': 'Arabic',
    'english': 'English',
    'huawei_guide': 'Huawei battery guide',
    'huawei_steps': 'To keep notifications and jobs working on Huawei devices:\n\n1. Open Settings > Battery > App launch.\n2. Find SceneClip.\n3. Choose "Manage manually".\n4. Enable: Auto-launch, Secondary launch, Run in background.\n\nNote: Names may vary slightly by EMUI version.',
    'job_done_title': 'Generation complete',
    'job_done_body': 'Your mock generation finished.',
    'job_interrupted': 'Job was interrupted. You can resume.',
    'no_scenes': 'No scenes yet. Write a script then tap "Split into scenes".',
    'export_note': 'Projects and scenes are saved locally on your device.',
    'reorder_hint': 'Drag to reorder',
    'untitled': 'Untitled project',
    'confirm_delete': 'Delete this project?',
    'yes': 'Yes',
    'no': 'No',
    'sample_result': 'Sample result',
    'scene_count': 'Scene count',
  };
}

class _L10nScope extends InheritedWidget {
  final Locale locale;
  const _L10nScope({required this.locale, required super.child});
  @override
  bool updateShouldNotify(_L10nScope old) => old.locale != locale;
}

class SceneClipApp extends StatefulWidget {
  final String initialLocaleCode;
  const SceneClipApp({super.key, required this.initialLocaleCode});

  @override
  State<SceneClipApp> createState() => _SceneClipAppState();

  static _SceneClipAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_SceneClipAppState>()!;
}

class _SceneClipAppState extends State<SceneClipApp> {
  late Locale _locale = Locale(widget.initialLocaleCode);
  Locale get locale => _locale;

  void setLocale(Locale locale) async {
    setState(() => _locale = locale);
    await StorageService().saveLocale(locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1E6F5C),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
    );
    final textTheme = GoogleFonts.cairoTextTheme(base.textTheme);
    return _L10nScope(
      locale: _locale,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SceneClip',
        locale: _locale,
        supportedLocales: const [AppLocale.ar, AppLocale.en],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: base.copyWith(
          textTheme: textTheme,
          appBarTheme: base.appBarTheme.copyWith(
            centerTitle: true,
            titleTextStyle: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: base.colorScheme.onSurface,
            ),
          ),
        ),
        builder: (context, child) {
          return Directionality(
            textDirection: _locale.languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const HomeScreen(),
      ),
    );
  }
}
