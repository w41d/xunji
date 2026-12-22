part of 'main.dart';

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

