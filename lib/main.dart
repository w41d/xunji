import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const MethodChannel _ch = MethodChannel('com.xunji.app/native');

// ---------------------------------------------------------------- native bridge

class NativeBridge {
  static Future<List<List<int>>> getPalettes() async {
    try {
      final res = await _ch.invokeMethod('getPalettes');
      if (res is List) {
        return res
            .map((p) => (p as List).map((v) => (v as num).toInt()).toList())
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  static Future<String?> loadRecords() async {
    try {
      return await _ch.invokeMethod<String>('loadRecords');
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveRecords(String data) async {
    try {
      await _ch.invokeMethod('saveRecords', {'data': data});
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> loadPrefs() async {
    try {
      final res = await _ch.invokeMethod('loadPrefs');
      if (res is Map) {
        return res.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  static Future<void> savePrefs(Map<String, dynamic> prefs) async {
    try {
      await _ch.invokeMethod('savePrefs', {'prefs': prefs});
    } catch (_) {}
  }
}

// ---------------------------------------------------------------- app state

const List<int> kTones = [0, 10, 50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 1000];
const int I0 = 0;
const int I50 = 2;
const int I100 = 3;
const int I200 = 4;
const int I700 = 9;
const int I800 = 10;
const int I900 = 11;

const List<String> kUiStyleNames = ['Material', 'Miuix'];
const List<int> kUiStyleOrder = [1, 0];
const int kUiMaterial = 0;
const int kUiMiuix = 1;

const List<String> kModeNames = ['跟随系统', '浅色', '深色'];
const int kModeFollow = 0;
const int kModeLight = 1;
const int kModeDark = 2;

const List<String> kStyleNames = [
  '海蓝', '天青', '薄荷', '靛紫',
  '暖橙', '珊瑚', '玫瑰', '琥珀',
  '墨绿', '酒红', '深靛', '石墨',
];

const List<Color> kPrimaryLight = [
  Color(0xFF2F6FB3), Color(0xFF0E8C99), Color(0xFF2E8B62), Color(0xFF5B5BD6),
  Color(0xFFC26A12), Color(0xFFC94F4A), Color(0xFFB8326E), Color(0xFFA87A1F),
  Color(0xFF1F6F5C), Color(0xFF7B2D3B), Color(0xFF2C3E8F), Color(0xFF3A3F47),
];

const List<Color> kPrimaryDark = [
  Color(0xFF63A8F0), Color(0xFF3FC6D4), Color(0xFF4CC38A), Color(0xFF8A8AF0),
  Color(0xFFF0A35E), Color(0xFFF07A73), Color(0xFFF06AA6), Color(0xFFD9B24C),
  Color(0xFF2F9E84), Color(0xFFB24A5C), Color(0xFF5C74D6), Color(0xFF9AA3AE),
];

Color _shiftHue(Color c, double deg) {
  final hsv = HSVColor.fromColor(c);
  return hsv.withHue((hsv.hue + deg + 360) % 360).toColor();
}

Color _blend(Color a, Color b, double t) => Color.lerp(a, b, t)!;

Color _fromInt(int v) => Color(0xFF000000 | (v & 0xFFFFFF));

class AppColors {
  final bool dark;
  final int uiStyle;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color tertiary;
  final Color primaryContainer;
  final Color bg;
  final Color card;
  final Color text;
  final Color sub;
  final Color border;
  final Color headerBg;
  final Color headerText;
  final Color pillBg;
  final Color pillText;
  final Color cardBorder;
  final double radiusCard;
  final double radiusField;
  final double radiusButton;
  final double radiusCell;
  final bool cardElevated;

  const AppColors({
    required this.dark,
    required this.uiStyle,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.tertiary,
    required this.primaryContainer,
    required this.bg,
    required this.card,
    required this.text,
    required this.sub,
    required this.border,
    required this.headerBg,
    required this.headerText,
    required this.pillBg,
    required this.pillText,
    required this.cardBorder,
    required this.radiusCard,
    required this.radiusField,
    required this.radiusButton,
    required this.radiusCell,
    required this.cardElevated,
  });

  static AppColors build({
    required bool dark,
    required int uiStyle,
    required int style,
    required bool monet,
    required List<List<int>> palettes,
  }) {
    final bool monetOn = monet && uiStyle == kUiMaterial && palettes.length >= 5;
    late Color p, onP, s, t, cBg, cCard, cText, cSub, cBorder, cContainer;

    if (monetOn) {
      final a1 = palettes[0], a2 = palettes[1], a3 = palettes[2], n1 = palettes[3], n2 = palettes[4];
      final fallback = dark ? kPrimaryDark[style] : kPrimaryLight[style];
      if (dark) {
        p = _fromInt(a1[I200]);
        onP = _fromInt(a1[I800]);
        s = _fromInt(a2[I200]);
        t = _fromInt(a3[I200]);
        cContainer = _fromInt(a1[I700]);
        cBg = _fromInt(n1[I900]);
        cCard = _fromInt(n1[I800]);
        cText = _fromInt(n1[I100]);
        cSub = _fromInt(n2[I200]);
        cBorder = _fromInt(n2[I700]);
      } else {
        p = _fromInt(a1[8]);
        onP = _fromInt(a1[I0]);
        s = _fromInt(a2[8]);
        t = _fromInt(a3[8]);
        cContainer = _fromInt(a1[I100]);
        cBg = _fromInt(n1[I50]);
        cCard = _fromInt(n1[I0]);
        cText = _fromInt(n1[I900]);
        cSub = _fromInt(n2[I700]);
        cBorder = _fromInt(n2[I200]);
      }
      // keep fallback referenced for safety
      assert(fallback != const Color(0x00000000) || true);
    } else {
      final seed = dark ? kPrimaryDark[style] : kPrimaryLight[style];
      p = seed;
      onP = seed.computeLuminance() > 0.62 ? const Color(0xFF101418) : Colors.white;
      s = _shiftHue(seed, -28);
      t = _shiftHue(seed, 36);
      if (uiStyle == kUiMiuix) {
        if (dark) {
          cBg = const Color(0xFF000000);
          cCard = const Color(0xFF1C1C1E);
          cText = const Color(0xFFF5F5F7);
          cSub = const Color(0xFF8E8E93);
          cBorder = const Color(0xFF2C2C2E);
          cContainer = _blend(p, cBg, 0.80);
        } else {
          cBg = const Color(0xFFF5F5F7);
          cCard = const Color(0xFFFFFFFF);
          cText = const Color(0xFF111111);
          cSub = const Color(0xFF8E8E93);
          cBorder = const Color(0xFFE5E5EA);
          cContainer = _blend(p, const Color(0xFFFFFFFF), 0.86);
        }
      } else {
        if (dark) {
          cBg = _blend(seed, const Color(0xFF0E1114), 0.93);
          cCard = _blend(seed, const Color(0xFF171B20), 0.91);
          cText = const Color(0xFFE7EDF2);
          cSub = const Color(0xFF8C99A4);
          cBorder = _blend(seed, const Color(0xFF2A3036), 0.82);
          cContainer = _blend(p, cBg, 0.72);
        } else {
          cBg = _blend(seed, const Color(0xFFFFFFFF), 0.95);
          cCard = const Color(0xFFFFFFFF);
          cText = const Color(0xFF1B232A);
          cSub = const Color(0xFF76838D);
          cBorder = _blend(seed, const Color(0xFFE2E7EA), 0.82);
          cContainer = _blend(p, const Color(0xFFFFFFFF), 0.86);
        }
      }
    }

    if (uiStyle == kUiMiuix) {
      return AppColors(
        dark: dark,
        uiStyle: uiStyle,
        primary: p,
        onPrimary: onP,
        secondary: s,
        tertiary: t,
        primaryContainer: cContainer,
        bg: cBg,
        card: cCard,
        text: cText,
        sub: cSub,
        border: cBorder,
        headerBg: cBg,
        headerText: cText,
        pillBg: cContainer,
        pillText: p,
        cardBorder: Colors.transparent,
        radiusCard: 20,
        radiusField: 14,
        radiusButton: 28,
        radiusCell: 14,
        cardElevated: true,
      );
    }

    return AppColors(
      dark: dark,
      uiStyle: uiStyle,
      primary: p,
      onPrimary: onP,
      secondary: s,
      tertiary: t,
      primaryContainer: cContainer,
      bg: cBg,
      card: cCard,
      text: cText,
      sub: cSub,
      border: cBorder,
      headerBg: p,
      headerText: onP,
      pillBg: onP.withValues(alpha: 0.20),
      pillText: onP,
      cardBorder: cBorder,
      radiusCard: 12,
      radiusField: 8,
      radiusButton: 14,
      radiusCell: 10,
      cardElevated: false,
    );
  }
}

class AppState extends ChangeNotifier {
  int mode = kModeDark;
  int style = 0;
  int uiStyle = kUiMaterial;
  bool monet = false;
  bool systemDark = false;
  List<List<int>> palettes = const [];
  Map<String, dynamic> records = <String, dynamic>{};

  bool get dark {
    if (mode == kModeLight) return false;
    if (mode == kModeDark) return true;
    return systemDark;
  }

  bool get monetAvailable => palettes.length >= 5;

  bool get monetEffective =>
      monet && uiStyle == kUiMaterial && monetAvailable;

  AppColors get colors => AppColors.build(
        dark: dark,
        uiStyle: uiStyle,
        style: style,
        monet: monetEffective,
        palettes: palettes,
      );

  Future<void> load() async {
    final prefs = await NativeBridge.loadPrefs();
    mode = (prefs['mode'] as num?)?.toInt() ?? kModeDark;
    style = (prefs['style'] as num?)?.toInt() ?? 0;
    uiStyle = (prefs['ui_style'] as num?)?.toInt() ?? kUiMaterial;
    monet = (prefs['monet'] as bool?) ?? false;
    if (style < 0 || style >= kStyleNames.length) style = 0;
    if (uiStyle != kUiMiuix) uiStyle = kUiMaterial;
    if (uiStyle != kUiMaterial) monet = false;
    palettes = await NativeBridge.getPalettes();
    final raw = await NativeBridge.loadRecords();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          records = decoded.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {}
    }
  }

  Future<void> _savePrefs() async {
    await NativeBridge.savePrefs({
      'mode': mode,
      'style': style,
      'ui_style': uiStyle,
      'monet': monet,
    });
  }

  void setSystemDark(bool v) {
    if (systemDark == v) return;
    systemDark = v;
    notifyListeners();
  }

  void setMode(int v) {
    mode = v;
    _savePrefs();
    notifyListeners();
  }

  void setStyle(int v) {
    style = v;
    _savePrefs();
    notifyListeners();
  }

  void setUiStyle(int v) {
    uiStyle = v;
    if (uiStyle != kUiMaterial) monet = false;
    _savePrefs();
    notifyListeners();
  }

  void setMonet(bool v) {
    if (uiStyle != kUiMaterial) return;
    monet = v;
    _savePrefs();
    notifyListeners();
  }

  void putDay(String key, Map<String, dynamic> day) {
    records[key] = day;
    NativeBridge.saveRecords(jsonEncode(records));
    notifyListeners();
  }

  void removeDay(String key) {
    records.remove(key);
    NativeBridge.saveRecords(jsonEncode(records));
    notifyListeners();
  }

  Map<String, dynamic>? getDay(String key) {
    final d = records[key];
    if (d is Map) return d.map((k, v) => MapEntry(k.toString(), v));
    return null;
  }
}

final AppState app = AppState();

// ---------------------------------------------------------------- helpers

const List<String> kWeekdays = ['日', '一', '二', '三', '四', '五', '六'];
const List<String> kWeekHeader = ['一', '二', '三', '四', '五', '六', '日'];

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String prettyDate(String key) {
  final p = key.split('-');
  final y = int.parse(p[0]);
  final m = int.parse(p[1]);
  final d = int.parse(p[2]);
  final wd = DateTime(y, m, d).weekday % 7; // 0=Sun
  return '$m月$d日 · 周${kWeekdays[wd]}';
}

BoxDecoration cardDecoration(AppColors c, {double? radius}) {
  return BoxDecoration(
    color: c.card,
    borderRadius: BorderRadius.circular(radius ?? c.radiusCard),
    border: c.cardBorder == Colors.transparent
        ? null
        : Border.all(color: c.cardBorder, width: 1),
    boxShadow: c.cardElevated
        ? const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            )
          ]
        : null,
  );
}

// ---------------------------------------------------------------- app root

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.load();
  runApp(const XunjiApp());
}

class XunjiApp extends StatefulWidget {
  const XunjiApp({super.key});

  @override
  State<XunjiApp> createState() => _XunjiAppState();
}

class _XunjiAppState extends State<XunjiApp> with WidgetsBindingObserver {
  String _themeSig = '';

  String _sig() => '${app.mode}|${app.style}|${app.uiStyle}|${app.monet}|${app.dark}|${app.palettes.length}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _themeSig = _sig();
    app.addListener(_onChanged);
  }

  @override
  void dispose() {
    app.removeListener(_onChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onChanged() {
    final s = _sig();
    if (s == _themeSig) return;
    _themeSig = s;
    if (mounted) setState(() {});
  }

  @override
  void didChangePlatformBrightness() {
    final b = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    app.setSystemDark(b == Brightness.dark);
  }

  @override
  Widget build(BuildContext context) {
    final c = app.colors;
    return MaterialApp(
      title: '训记',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: c.dark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: c.bg,
        colorScheme: ColorScheme(
          brightness: c.dark ? Brightness.dark : Brightness.light,
          primary: c.primary,
          onPrimary: c.onPrimary,
          secondary: c.secondary,
          onSecondary: c.onPrimary,
          error: const Color(0xFFB3261E),
          onError: Colors.white,
          surface: c.card,
          onSurface: c.text,
          tertiary: c.tertiary,
          onTertiary: c.onPrimary,
          outline: c.border,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          },
        ),
        splashFactory: InkRipple.splashFactory,
      ),
      home: const HomePage(),
    );
  }
}

// ---------------------------------------------------------------- shared widgets

class HeaderBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;

  const HeaderBar({super.key, required this.title, this.onBack, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final c = app.colors;
    final top = MediaQuery.of(context).padding.top;
    return Container(
      color: c.headerBg,
      padding: EdgeInsets.fromLTRB(onBack != null ? 8 : 18, top + 12, 14, 14),
      child: Row(
        children: [
          if (onBack != null)
            InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                child: Text(
                  '‹',
                  style: TextStyle(color: c.headerText, fontSize: 30, height: 1.0),
                ),
              ),
            ),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: c.headerText,
                fontSize: (c.uiStyle == kUiMiuix ? 24 : 19),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const PillButton({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = app.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: c.pillBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(color: c.pillText, fontSize: 14),
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = app.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
      child: Text(text, style: TextStyle(color: c.sub, fontSize: 13)),
    );
  }
}

// ---------------------------------------------------------------- toast

// 屏幕下方只显示一行文字的轻提示，不带背景框。
OverlayEntry? _activeToast;

void showToast(BuildContext context, String message) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _activeToast?.remove();
  _activeToast = null;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      message: message,
      onDone: () {
        if (_activeToast == entry) _activeToast = null;
        if (entry.mounted) entry.remove();
      },
    ),
  );
  _activeToast = entry;
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  final String message;
  final VoidCallback onDone;
  const _Toast({required this.message, required this.onDone});

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _ac;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _ac.forward();
    Future.delayed(const Duration(milliseconds: 1200), () async {
      if (!mounted) return;
      await _ac.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = app.colors;
    final bottom = MediaQuery.of(context).padding.bottom;
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottom + 56,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _ac,
          child: Text(
            widget.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.text,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
              shadows: [
                Shadow(color: c.bg, blurRadius: 10),
                Shadow(color: c.bg, blurRadius: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OptionTile extends StatelessWidget {
  final String text;
  final bool selected;
  final Color? swatch;
  final bool enabled;
  final VoidCallback onTap;

  const OptionTile({
    super.key,
    required this.text,
    required this.selected,
    this.swatch,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = app.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(c.radiusCard),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: selected ? c.primaryContainer : c.card,
              borderRadius: BorderRadius.circular(c.radiusCard),
              border: c.cardBorder == Colors.transparent
                  ? null
                  : Border.all(
                      color: selected ? c.primary : c.cardBorder,
                      width: 1,
                    ),
              boxShadow: c.cardElevated
                  ? const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      )
                    ]
                  : null,
            ),
            child: Row(
              children: [
                if (swatch != null) ...[
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: selected ? c.primary : c.text,
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                if (selected)
                  Text(
                    '✓',
                    style: TextStyle(color: c.primary, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- home page

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime shown = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final c = app.colors;
    final now = DateTime.now();
    final todayKey = dateKey(now);
    final year = shown.year;
    final month = shown.month;
    final first = DateTime(year, month, 1);
    final firstCol = first.weekday - 1; // Mon=0
    final days = DateTime(year, month + 1, 0).day;
    final cells = ((firstCol + days + 6) ~/ 7) * 7;
    final prefix = '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
    final keys = app.records.keys.where((k) => k.startsWith(prefix)).toList()
      ..sort((a, b) => b.compareTo(a));

    final statusStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.light : Brightness.dark,
      statusBarBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.bg,
      systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle,
      child: Scaffold(
        backgroundColor: c.bg,
        body: Column(
          children: [
            HeaderBar(
              title: '训记',
              actions: [
                PillButton(
                  text: '设置',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  ),
                ),
                const SizedBox(width: 8),
                PillButton(
                  text: '＋ 记今天',
                  onTap: () => _openDay(dateKey(DateTime.now())),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => setState(() => shown = DateTime(year, month - 1, 1)),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              child: Text('‹', style: TextStyle(color: c.primary, fontSize: 26)),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                '$year年$month月',
                                style: TextStyle(
                                  color: c.text,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => shown = DateTime(year, month + 1, 1)),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              child: Text('›', style: TextStyle(color: c.primary, fontSize: 26)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          for (final w in kWeekHeader)
                            Expanded(
                              child: Center(
                                child: Text(w, style: TextStyle(color: c.sub, fontSize: 12)),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cells,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                          childAspectRatio: 1.0,
                        ),
                        itemBuilder: (ctx, idx) {
                          final day = idx - firstCol + 1;
                          if (day < 1 || day > days) {
                            return const SizedBox.shrink();
                          }
                          final k = dateKey(DateTime(year, month, day));
                          final has = app.records.containsKey(k);
                          final isToday = k == todayKey;
                          return InkWell(
                            onTap: () => _openDay(k),
                            borderRadius: BorderRadius.circular(c.radiusCell),
                            child: Container(
                              decoration: BoxDecoration(
                                color: has ? c.primaryContainer : Colors.transparent,
                                borderRadius: BorderRadius.circular(c.radiusCell),
                                border: isToday
                                    ? Border.all(color: c.tertiary, width: 1.4)
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$day',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: (has || isToday) ? c.primary : c.text,
                                      fontWeight: has ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  Text(
                                    '●',
                                    style: TextStyle(
                                      fontSize: 8,
                                      height: 1.0,
                                      color: has ? c.primary : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                      child: Text('本月记录', style: TextStyle(color: c.sub, fontSize: 13)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: keys.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                              child: Text(
                                '这个月还没有记录\n点右上角「＋ 记今天」开始第一篇',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: c.sub, fontSize: 14, height: 1.6),
                              ),
                            )
                          : Column(
                              children: [
                                for (final k in keys) _buildRecordCard(context, k),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, String k) {
    final c = app.colors;
    final day = app.getDay(k) ?? <String, dynamic>{};
    final title = (day['title'] ?? '').toString();
    final note = (day['note'] ?? '').toString();
    final exs = day['exercises'];
    final exCount = exs is List ? exs.length : 0;
    final parts = <String>[];
    if (exCount > 0) parts.add('$exCount 个动作');
    if (note.isNotEmpty) {
      parts.add(note.length > 24 ? '${note.substring(0, 24)}…' : note);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _openDay(k),
        borderRadius: BorderRadius.circular(c.radiusCard),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: cardDecoration(c),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(prettyDate(k), style: TextStyle(color: c.sub, fontSize: 12)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  title.isEmpty ? '训练记录' : title,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (parts.isNotEmpty)
                Text(parts.join(' · '), style: TextStyle(color: c.sub, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  void _openDay(String k) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DayPage(dateKey: k)),
    );
  }
}

// ---------------------------------------------------------------- day page

class ExControllers {
  final TextEditingController name;
  final TextEditingController weight;
  final TextEditingController sets;
  final TextEditingController reps;

  ExControllers({String n = '', String w = '', String s = '', String r = ''})
      : name = TextEditingController(text: n),
        weight = TextEditingController(text: w),
        sets = TextEditingController(text: s),
        reps = TextEditingController(text: r);

  bool get isEmpty =>
      name.text.trim().isEmpty &&
      weight.text.trim().isEmpty &&
      sets.text.trim().isEmpty &&
      reps.text.trim().isEmpty;

  void dispose() {
    name.dispose();
    weight.dispose();
    sets.dispose();
    reps.dispose();
  }
}

class DayPage extends StatefulWidget {
  final String dateKey;
  const DayPage({super.key, required this.dateKey});

  @override
  State<DayPage> createState() => _DayPageState();
}

class _DayPageState extends State<DayPage> {
  late TextEditingController titleCtrl;
  late TextEditingController noteCtrl;
  final List<ExControllers> rows = [];
  bool existed = false;

  @override
  void initState() {
    super.initState();
    titleCtrl = TextEditingController();
    noteCtrl = TextEditingController();
    final day = app.getDay(widget.dateKey);
    if (day != null) {
      existed = true;
      titleCtrl.text = (day['title'] ?? '').toString();
      noteCtrl.text = (day['note'] ?? '').toString();
      final exs = day['exercises'];
      if (exs is List) {
        for (final e in exs) {
          if (e is Map) {
            rows.add(ExControllers(
              n: (e['name'] ?? '').toString(),
              w: (e['weight'] ?? '').toString(),
              s: (e['sets'] ?? '').toString(),
              r: (e['reps'] ?? '').toString(),
            ));
          }
        }
      }
    }
    if (rows.isEmpty) rows.add(ExControllers());
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    noteCtrl.dispose();
    for (final r in rows) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final c = app.colors;
    final statusStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.light : Brightness.dark,
      statusBarBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.bg,
      systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle,
      child: Scaffold(
        backgroundColor: c.bg,
        body: Column(
          children: [
            HeaderBar(
              title: prettyDate(widget.dateKey),
              onBack: () => Navigator.of(context).pop(),
              actions: [
                if (existed)
                  PillButton(
                    text: '删除',
                    onTap: () => _confirmDelete(context),
                  ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionLabel('今天练了什么'),
                    _field(titleCtrl, '例如：胸 + 三头 / 腿部日', false, fontSize: 16),
                    SectionLabel('动作（动作名 · 重量kg · 组 · 次）'),
                    Column(
                      children: [
                        for (int i = 0; i < rows.length; i++) _buildExRow(i),
                      ],
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => setState(() => rows.add(ExControllers())),
                      borderRadius: BorderRadius.circular(c.radiusButton),
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.uiStyle == kUiMiuix ? c.primaryContainer : c.card,
                          borderRadius: BorderRadius.circular(c.radiusButton),
                          border: c.uiStyle == kUiMiuix
                              ? null
                              : Border.all(color: c.primary, width: 1),
                        ),
                        child: Text(
                          '＋ 添加动作',
                          style: TextStyle(color: c.primary, fontSize: 14),
                        ),
                      ),
                    ),
                    SectionLabel('日记 / 备注'),
                    _field(noteCtrl, '今天的状态、感受、下次要注意什么…', true, minLines: 4, fontSize: 15),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
              child: InkWell(
                onTap: _save,
                borderRadius: BorderRadius.circular(c.radiusButton),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(c.radiusButton),
                  ),
                  child: Text(
                    '保存',
                    style: TextStyle(
                      color: c.onPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    bool multiline, {
    int minLines = 1,
    double fontSize = 14,
  }) {
    final c = app.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(c.radiusField),
      borderSide: c.cardBorder == Colors.transparent
          ? BorderSide.none
          : BorderSide(color: c.cardBorder, width: 1),
    );
    return TextField(
      controller: ctrl,
      minLines: multiline ? minLines : 1,
      maxLines: multiline ? null : 1,
      style: TextStyle(color: c.text, fontSize: fontSize),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: c.sub, fontSize: 14),
        filled: true,
        fillColor: c.card,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(c.radiusField),
          borderSide: BorderSide(color: c.primary, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildExRow(int i) {
    final c = app.colors;
    final r = rows[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(flex: 26, child: _miniField(r.name, '动作名', false)),
          const SizedBox(width: 4),
          Expanded(flex: 11, child: _miniField(r.weight, 'kg', true)),
          const SizedBox(width: 4),
          Expanded(flex: 9, child: _miniField(r.sets, '组', false)),
          const SizedBox(width: 4),
          Expanded(flex: 9, child: _miniField(r.reps, '次', false)),
          InkWell(
            onTap: () {
              setState(() {
                rows.removeAt(i);
                r.dispose();
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Text('×', style: TextStyle(color: c.sub, fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniField(TextEditingController ctrl, String hint, bool decimal) {
    final c = app.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(c.radiusField),
      borderSide: c.cardBorder == Colors.transparent
          ? BorderSide.none
          : BorderSide(color: c.cardBorder, width: 1),
    );
    return TextField(
      controller: ctrl,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: TextStyle(color: c.text, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: c.sub, fontSize: 14),
        filled: true,
        fillColor: c.card,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(c.radiusField),
          borderSide: BorderSide(color: c.primary, width: 1.4),
        ),
      ),
    );
  }

  void _save() {
    final title = titleCtrl.text.trim();
    final note = noteCtrl.text.trim();
    final exs = <Map<String, String>>[];
    for (final r in rows) {
      final n = r.name.text.trim();
      final w = r.weight.text.trim();
      final s = r.sets.text.trim();
      final rp = r.reps.text.trim();
      if (n.isEmpty && w.isEmpty && s.isEmpty && rp.isEmpty) continue;
      exs.add({'name': n, 'weight': w, 'sets': s, 'reps': rp});
    }
    if (title.isEmpty && note.isEmpty && exs.isEmpty) {
      app.removeDay(widget.dateKey);
      showToast(context, '空的，没有保存');
      Navigator.of(context).pop();
      return;
    }
    app.putDay(widget.dateKey, {'title': title, 'note': note, 'exercises': exs});
    showToast(context, '已保存');
    Navigator.of(context).pop();
  }

  void _confirmDelete(BuildContext context) {
    final c = app.colors;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text('删除这天的记录？', style: TextStyle(color: c.text)),
        content: Text('删除后无法恢复', style: TextStyle(color: c.sub)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('取消', style: TextStyle(color: c.sub)),
          ),
          TextButton(
            onPressed: () {
              app.removeDay(widget.dateKey);
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: Text('删除', style: TextStyle(color: c.primary)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- settings page

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final c = app.colors;
    final statusStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.light : Brightness.dark,
      statusBarBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.bg,
      systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle,
      child: Scaffold(
        backgroundColor: c.bg,
        body: Column(
          children: [
            HeaderBar(
              title: '设置',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
                children: [
                  Container(
                    decoration: cardDecoration(c),
                    child: Column(
                      children: [
                        _styleRow(context),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(height: 1, color: c.border),
                        ),
                        _themeRow(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _styleRow(BuildContext context) {
    final c = app.colors;
    return InkWell(
      onTap: () => _showStylePicker(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CustomPaint(painter: SlidersIconPainter(c.text)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('界面风格',
                      style: TextStyle(
                          color: c.text, fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text('选择应用的界面风格', style: TextStyle(color: c.sub, fontSize: 13)),
                ],
              ),
            ),
            Text(kUiStyleNames[app.uiStyle], style: TextStyle(color: c.sub, fontSize: 15)),
            const SizedBox(width: 6),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.keyboard_arrow_up, size: 14, color: c.sub),
                Icon(Icons.keyboard_arrow_down, size: 14, color: c.sub),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeRow(BuildContext context) {
    final c = app.colors;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ThemePage()),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CustomPaint(painter: PaletteIconPainter(c.text, c.card)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('主题设置',
                      style: TextStyle(
                          color: c.text, fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text('自定义更多主题', style: TextStyle(color: c.sub, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 24, color: c.sub),
          ],
        ),
      ),
    );
  }

  void _showStylePicker(BuildContext context) {
    final c = app.colors;
    const blue = Color(0xFF3482FF);
    showDialog<void>(
      context: context,
      barrierColor: Colors.black38,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final ui in kUiStyleOrder)
                InkWell(
                  onTap: () {
                    app.setUiStyle(ui);
                    Navigator.of(ctx).pop();
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            kUiStyleNames[ui],
                            style: TextStyle(
                              color: app.uiStyle == ui ? blue : c.text,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (app.uiStyle == ui)
                          const Icon(Icons.check, color: blue, size: 22),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SlidersIconPainter extends CustomPainter {
  final Color color;
  SlidersIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width, h = size.height;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTRB(1.5, 3, w - 1.5, h - 7),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(rect, p);
    canvas.drawLine(Offset(w * 0.35, h - 7), Offset(w * 0.35, h - 3), p);
    canvas.drawLine(Offset(w * 0.65, h - 7), Offset(w * 0.65, h - 3), p);
    canvas.drawLine(Offset(w * 0.35, h - 3), Offset(w * 0.65, h - 3), p);
    final y1 = h * 0.38, y2 = h * 0.58;
    canvas.drawLine(Offset(w * 0.22, y1), Offset(w * 0.78, y1), p);
    canvas.drawLine(Offset(w * 0.22, y2), Offset(w * 0.78, y2), p);
    final fill = Paint()..color = color;
    canvas.drawCircle(Offset(w * 0.42, y1), 1.7, fill);
    canvas.drawCircle(Offset(w * 0.62, y2), 1.7, fill);
  }

  @override
  bool shouldRepaint(covariant SlidersIconPainter old) => old.color != color;
}

class PaletteIconPainter extends CustomPainter {
  final Color color;
  final Color hole;
  PaletteIconPainter(this.color, this.hole);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fill = Paint()..color = color;
    canvas.drawOval(Rect.fromLTRB(1, 2, w - 1, h - 2), fill);
    final cut = Paint()..color = hole;
    canvas.drawCircle(Offset(w * 0.30, h * 0.38), 2.3, cut);
    canvas.drawCircle(Offset(w * 0.54, h * 0.28), 2.3, cut);
    canvas.drawCircle(Offset(w * 0.72, h * 0.45), 2.3, cut);
    canvas.drawCircle(Offset(w * 0.68, h * 0.74), 3.0, cut);
  }

  @override
  bool shouldRepaint(covariant PaletteIconPainter old) =>
      old.color != color || old.hole != hole;
}

// ---------------------------------------------------------------- theme page

class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final c = app.colors;
    final statusStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.light : Brightness.dark,
      statusBarBrightness: c.headerText.computeLuminance() > 0.55 ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.bg,
      systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
    );
    final isMaterial = app.uiStyle == kUiMaterial;
    final monetSupported = isMaterial && app.monetAvailable;
    final monetOn = app.monetEffective;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle,
      child: Scaffold(
        backgroundColor: c.bg,
        body: Column(
          children: [
            HeaderBar(
              title: '主题',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                children: [
                  const SectionLabel('外观模式'),
                  for (int i = 0; i < kModeNames.length; i++)
                    OptionTile(
                      text: kModeNames[i],
                      selected: app.mode == i,
                      onTap: () => app.setMode(i),
                    ),
                  const SectionLabel('主题'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Opacity(
                      opacity: monetSupported ? 1 : 0.45,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
                        decoration: cardDecoration(c),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '启用动态取色',
                                    style: TextStyle(
                                      color: isMaterial ? c.text : c.sub,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    !isMaterial
                                        ? '仅 Material 风格支持壁纸动态取色'
                                        : (app.monetAvailable
                                            ? 'AOSP 动态取色 · 5 组系统色调板（Android 12+）'
                                            : '当前系统不支持，需要 Android 12 及以上'),
                                    style: TextStyle(color: c.sub, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: monetOn,
                              onChanged: monetSupported
                                  ? (v) => app.setMonet(v)
                                  : null,
                              activeThumbColor: c.primary,
                              activeTrackColor: c.primaryContainer,
                              inactiveThumbColor: c.sub,
                              inactiveTrackColor: c.border,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                    child: Text(
                      !isMaterial
                          ? '当前为 Miuix 风格；切换到 Material 后可启用动态取色'
                          : (!app.monetAvailable
                              ? '当前系统不支持动态取色，可直接从下方预设色卡中选择'
                              : (monetOn
                                  ? '已使用系统壁纸生成的 accent1/2/3 与 neutral1/2 色调板；关闭开关后可手动挑选下方预设色卡'
                                  : '开启后使用系统壁纸生成的 5 组色调板（65 个动态色）；关闭时可从下方色卡中挑选')),
                      style: TextStyle(color: c.sub, fontSize: 12, height: 1.4),
                    ),
                  ),
                  for (int group = 0; group < 3; group++) ...[
                    if (group > 0) const SizedBox(height: 10),
                    for (int i = group * 4; i < group * 4 + 4; i++)
                      OptionTile(
                        text: kStyleNames[i],
                        selected: !monetOn && app.style == i,
                        swatch: c.dark ? kPrimaryDark[i] : kPrimaryLight[i],
                        enabled: !monetOn,
                        onTap: () {
                          if (monetOn) {
                            showToast(context, '请先关闭动态取色');
                            return;
                          }
                          app.setStyle(i);
                        },
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
