import 'dart:convert';

// ---------------------------------------------------------------- 日期

const List<String> kWeekdays = ['日', '一', '二', '三', '四', '五', '六'];
const List<String> kWeekHeader = ['一', '二', '三', '四', '五', '六', '日'];

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String prettyDate(String key) {
  final p = key.split('-');
  if (p.length != 3) return key;
  final y = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  final d = int.tryParse(p[2]);
  if (y == null || m == null || d == null) return key;
  final wd = DateTime(y, m, d).weekday % 7; // 0=Sun
  return '$m月$d日 · 周${kWeekdays[wd]}';
}

// ---------------------------------------------------------------- 容量统计

double _num(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) {
    final t = v.trim().replaceAll(',', '');
    return double.tryParse(t) ?? 0;
  }
  return 0;
}

/// 单日训练容量：每条动作 重量(kg) × 组 × 次，缺项按 0 计。
int dayVolume(Map<String, dynamic> day) {
  final exs = day['exercises'];
  if (exs is! List) return 0;
  double total = 0;
  for (final e in exs) {
    if (e is! Map) continue;
    final w = _num(e['weight']);
    final s = _num(e['sets']);
    final r = _num(e['reps']);
    if (w > 0 && s > 0 && r > 0) total += w * s * r;
  }
  return total.round();
}

/// 12345 -> "12,345"
String formatVolume(int v) {
  final s = v.abs().toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return (v < 0 ? '-' : '') + buf.toString();
}

/// 某个月（prefix 形如 2026-12）的训练天数与总容量。
Map<String, int> monthSummary(Map<String, dynamic> records, String prefix) {
  int days = 0;
  int volume = 0;
  records.forEach((k, v) {
    if (!k.startsWith(prefix)) return;
    days++;
    if (v is Map) volume += dayVolume(v.map((a, b) => MapEntry(a.toString(), b)));
  });
  return {'days': days, 'volume': volume};
}

// ---------------------------------------------------------------- 动作历史

/// 历史记录里出现过的动作名，按出现次数从多到少排序。
List<String> historyActions(Map<String, dynamic> records, {String? excludeKey, int limit = 12}) {
  final count = <String, int>{};
  records.forEach((k, v) {
    if (k == excludeKey || v is! Map) return;
    final exs = v['exercises'];
    if (exs is! List) return;
    for (final e in exs) {
      if (e is! Map) continue;
      final n = (e['name'] ?? '').toString().trim();
      if (n.isEmpty) continue;
      count[n] = (count[n] ?? 0) + 1;
    }
  });
  final names = count.keys.toList()
    ..sort((a, b) {
      final c = count[b]!.compareTo(count[a]!);
      return c != 0 ? c : a.compareTo(b);
    });
  return names.take(limit).toList();
}

/// 合并手动固定的常用动作和历史动作建议：固定项排前面，历史项按出现次数排后面，
/// 已经填进当天动作行的名字不再出现。
List<String> actionChips(
  List<String> pinned,
  List<String> history,
  Iterable<String> used, {
  int historyLimit = 10,
}) {
  final skip = used.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
  final out = <String>[];
  for (final n in pinned) {
    final t = n.trim();
    if (t.isEmpty || skip.contains(t) || out.contains(t)) continue;
    out.add(t);
  }
  int added = 0;
  for (final n in history) {
    final t = n.trim();
    if (t.isEmpty || skip.contains(t) || out.contains(t)) continue;
    if (added >= historyLimit) break;
    out.add(t);
    added++;
  }
  return out;
}

/// 取 [beforeKey] 之前最近一次有动作的记录，用于「复制上次训练」。
List<Map<String, String>> lastWorkout(Map<String, dynamic> records, String beforeKey) {
  final keys = records.keys.where((k) => k.compareTo(beforeKey) < 0).toList()..sort((a, b) => b.compareTo(a));
  for (final k in keys) {
    final v = records[k];
    if (v is! Map) continue;
    final exs = v['exercises'];
    if (exs is! List) continue;
    final out = <Map<String, String>>[];
    for (final e in exs) {
      if (e is! Map) continue;
      final n = (e['name'] ?? '').toString().trim();
      final w = (e['weight'] ?? '').toString().trim();
      final s = (e['sets'] ?? '').toString().trim();
      final r = (e['reps'] ?? '').toString().trim();
      if (n.isEmpty && w.isEmpty && s.isEmpty && r.isEmpty) continue;
      out.add({'name': n, 'weight': w, 'sets': s, 'reps': r});
    }
    if (out.isNotEmpty) return out;
  }
  return const [];
}

// ---------------------------------------------------------------- 备份

/// 校验并规范化备份文件内容；格式不对抛 [FormatException]。
Map<String, dynamic> parseBackup(String text) {
  dynamic decoded;
  try {
    decoded = jsonDecode(text);
  } catch (_) {
    throw const FormatException('不是有效的 JSON 文件');
  }
  if (decoded is! Map) {
    throw const FormatException('备份内容不是记录集合');
  }
  final out = <String, dynamic>{};
  decoded.forEach((k, v) {
    final key = k.toString();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(key)) return;
    if (v is! Map) return;
    final exs = <Map<String, String>>[];
    final rawEx = v['exercises'];
    if (rawEx is List) {
      for (final e in rawEx) {
        if (e is! Map) continue;
        exs.add({
          'name': (e['name'] ?? '').toString(),
          'weight': (e['weight'] ?? '').toString(),
          'sets': (e['sets'] ?? '').toString(),
          'reps': (e['reps'] ?? '').toString(),
        });
      }
    }
    out[key] = {
      'title': (v['title'] ?? '').toString(),
      'note': (v['note'] ?? '').toString(),
      'exercises': exs,
    };
  });
  if (out.isEmpty) {
    throw const FormatException('里面没有可用的训练记录');
  }
  return out;
}
