import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'records.dart';

part 'theme.dart';
part 'state.dart';
part 'widgets.dart';
part 'home_page.dart';
part 'day_page.dart';
part 'search_page.dart';
part 'settings_page.dart';

const MethodChannel _ch = MethodChannel('com.xunji.app/native');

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
    final b = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    app.setSystemDark(b == Brightness.dark);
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
