part of 'main.dart';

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

  /// 返回是否真正写盘成功。
  static Future<bool> saveRecords(String data) async {
    try {
      final res = await _ch.invokeMethod('saveRecords', {'data': data});
      return res == true;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> recoverCorrupt() async {
    try {
      final res = await _ch.invokeMethod('recoverCorrupt');
      if (res is Map) {
        return res.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return <String, dynamic>{};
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

  /// 返回 true 已导出，false 失败，null 用户取消。
  static Future<bool?> exportBackup() async {
    try {
      final res = await _ch.invokeMethod('exportBackup');
      if (res == null) return null;
      return res == true;
    } catch (_) {
      return false;
    }
  }

  /// 返回备份文件文本，用户取消或失败返回 null。
  static Future<String?> importBackup() async {
    try {
      return await _ch.invokeMethod<String>('importBackup');
    } catch (_) {
      return null;
    }
  }

  static Future<String> getVersion() async {
    try {
      return await _ch.invokeMethod<String>('getVersion') ?? '';
    } catch (_) {
      return '';
    }
  }

  static Future<bool> openUrl(String url) async {
    try {
      final res = await _ch.invokeMethod('openUrl', {'url': url});
      return res == true;
    } catch (_) {
      return false;
    }
  }
}

// ---------------------------------------------------------------- app state

class AppState extends ChangeNotifier {
  int mode = kModeDark;
  int style = 0;
  int uiStyle = kUiMaterial;
  bool monet = false;
  bool systemDark = false;
  List<List<int>> palettes = const [];
  Map<String, dynamic> records = <String, dynamic>{};
  String appVersion = '';
  List<String> quickActions = <String>[];

  /// 启动时发现记录文件损坏的提示，用户确认后清空。
  String? loadWarning;

  AppColors? _colorsCache;
  String _colorsCacheSig = '';

  bool get dark {
    if (mode == kModeLight) return false;
    if (mode == kModeDark) return true;
    return systemDark;
  }

  bool get monetAvailable => palettes.length >= 5;

  bool get monetEffective =>
      monet && uiStyle == kUiMaterial && monetAvailable;

  AppColors get colors {
    final sig = '${dark ? 1 : 0}|$uiStyle|$style|${monetEffective ? 1 : 0}|'
        '${palettes.length}|${palettes.isNotEmpty ? palettes[0][8] : 0}';
    if (_colorsCache != null && sig == _colorsCacheSig) {
      return _colorsCache!;
    }
    _colorsCacheSig = sig;
    _colorsCache = AppColors.build(
      dark: dark,
      uiStyle: uiStyle,
      style: style,
      monet: monetEffective,
      palettes: palettes,
    );
    return _colorsCache!;
  }

  Map<String, dynamic>? _tryParse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {}
    return null;
  }

  Future<void> load() async {
    final prefs = await NativeBridge.loadPrefs();
    mode = (prefs['mode'] as num?)?.toInt() ?? kModeDark;
    style = (prefs['style'] as num?)?.toInt() ?? 0;
    uiStyle = (prefs['ui_style'] as num?)?.toInt() ?? kUiMaterial;
    monet = (prefs['monet'] as bool?) ?? false;
    quickActions = _parseQuickActions(prefs['quick_actions']);
    if (style < 0 || style >= kStyleNames.length) style = 0;
    if (uiStyle != kUiMiuix) uiStyle = kUiMaterial;
    if (uiStyle != kUiMaterial) monet = false;
    palettes = await NativeBridge.getPalettes();
    appVersion = await NativeBridge.getVersion();

    final raw = await NativeBridge.loadRecords();
    if (raw != null && raw.isNotEmpty) {
      final parsed = _tryParse(raw);
      if (parsed != null) {
        records = parsed;
      } else {
        // 主文件坏了：让原生层把坏文件改名留证，并尝试用 .bak 恢复
        final rec = await NativeBridge.recoverCorrupt();
        final recovered = rec['recovered'];
        final ok = recovered is String && recovered.isNotEmpty ? _tryParse(recovered) : null;
        if (ok != null) {
          records = ok;
          loadWarning = '记录文件损坏，已从上次的备份恢复';
        } else {
          records = <String, dynamic>{};
          loadWarning = '记录文件损坏，坏文件已另存为 trainlog.json.bad，没有删除';
        }
      }
    }
  }

  void dismissWarning() {
    if (loadWarning == null) return;
    loadWarning = null;
    notifyListeners();
  }

  Future<void> _savePrefs() async {
    await NativeBridge.savePrefs({
      'mode': mode,
      'style': style,
      'ui_style': uiStyle,
      'monet': monet,
      'quick_actions': jsonEncode(quickActions),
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

  List<String> _parseQuickActions(dynamic raw) {
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final out = <String>[];
          for (final v in decoded) {
            final n = v.toString().trim();
            if (n.isNotEmpty && !out.contains(n)) out.add(n);
          }
          return out;
        }
      } catch (_) {}
    }
    return <String>[];
  }

  /// 手动添加一个常用动作；空的或已存在返回 false。
  Future<bool> addQuickAction(String name) async {
    final n = name.trim();
    if (n.isEmpty || quickActions.contains(n)) return false;
    quickActions = [...quickActions, n];
    notifyListeners();
    await _savePrefs();
    return true;
  }

  Future<void> removeQuickAction(String name) async {
    if (!quickActions.contains(name)) return;
    quickActions = quickActions.where((e) => e != name).toList();
    notifyListeners();
    await _savePrefs();
  }

  /// 保存一天；写盘失败时回滚内存并返回 false。
  Future<bool> putDay(String key, Map<String, dynamic> day) async {
    final had = records.containsKey(key);
    final old = records[key];
    records[key] = day;
    final ok = await NativeBridge.saveRecords(jsonEncode(records));
    if (!ok) {
      if (had) {
        records[key] = old;
      } else {
        records.remove(key);
      }
    }
    notifyListeners();
    return ok;
  }

  Future<bool> removeDay(String key) async {
    if (!records.containsKey(key)) return true;
    final old = records.remove(key);
    final ok = await NativeBridge.saveRecords(jsonEncode(records));
    if (!ok) {
      records[key] = old;
    }
    notifyListeners();
    return ok;
  }

  Future<bool> replaceAll(Map<String, dynamic> next) async {
    final old = records;
    records = Map<String, dynamic>.from(next);
    final ok = await NativeBridge.saveRecords(jsonEncode(records));
    if (!ok) {
      records = old;
    }
    notifyListeners();
    return ok;
  }

  Map<String, dynamic>? getDay(String key) {
    final d = records[key];
    if (d is Map) return d.map((k, v) => MapEntry(k.toString(), v));
    return null;
  }
}

final AppState app = AppState();
