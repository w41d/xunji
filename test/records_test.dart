import 'package:flutter_test/flutter_test.dart';
import 'package:xunji/records.dart';

void main() {
  test('dateKey 补零', () {
    expect(dateKey(DateTime(2026, 3, 7)), '2026-03-07');
    expect(dateKey(DateTime(2026, 12, 31)), '2026-12-31');
  });

  test('prettyDate', () {
    expect(prettyDate('2026-12-20'), '12月20日 · 周日');
    expect(prettyDate('bad'), 'bad');
  });

  test('dayVolume 计算容量，缺项按 0', () {
    final day = {
      'exercises': [
        {'name': '卧推', 'weight': '45', 'sets': '4', 'reps': '8'},
        {'name': '飞鸟', 'weight': '12.5', 'sets': '3', 'reps': '12'},
        {'name': '没填重量', 'weight': '', 'sets': '3', 'reps': '10'},
      ]
    };
    expect(dayVolume(day), 45 * 4 * 8 + (12.5 * 3 * 12).round());
    expect(dayVolume({'exercises': []}), 0);
    expect(dayVolume({}), 0);
  });

  test('formatVolume 千分位', () {
    expect(formatVolume(0), '0');
    expect(formatVolume(999), '999');
    expect(formatVolume(12345), '12,345');
    expect(formatVolume(1234567), '1,234,567');
  });

  test('monthSummary 只统计当月', () {
    final records = {
      '2026-12-01': {
        'exercises': [
          {'name': '深蹲', 'weight': '60', 'sets': '5', 'reps': '5'}
        ]
      },
      '2026-12-20': {'title': '跑步', 'exercises': []},
      '2026-11-30': {
        'exercises': [
          {'name': '硬拉', 'weight': '80', 'sets': '3', 'reps': '5'}
        ]
      },
    };
    final s = monthSummary(records, '2026-12');
    expect(s['days'], 2);
    expect(s['volume'], 60 * 5 * 5);
  });

  test('historyActions 按频次排序并排除当天', () {
    final records = {
      '2026-12-01': {
        'exercises': [
          {'name': '卧推'},
          {'name': '飞鸟'},
        ]
      },
      '2026-12-05': {
        'exercises': [
          {'name': '卧推'},
          {'name': '深蹲'},
        ]
      },
      '2026-12-09': {
        'exercises': [
          {'name': '不该出现'},
        ]
      },
    };
    final names = historyActions(records, excludeKey: '2026-12-09');
    expect(names.first, '卧推');
    expect(names.contains('不该出现'), false);
    expect(names.contains('深蹲'), true);
  });

  test('lastWorkout 取更早的最近一次', () {
    final records = {
      '2026-12-01': {
        'exercises': [
          {'name': '卧推', 'weight': '40', 'sets': '3', 'reps': '10'}
        ]
      },
      '2026-12-05': {
        'exercises': [
          {'name': '深蹲', 'weight': '60', 'sets': '5', 'reps': '5'}
        ]
      },
      '2026-12-09': {'title': '只有标题', 'exercises': []},
    };
    final last = lastWorkout(records, '2026-12-09');
    expect(last.length, 1);
    expect(last.first['name'], '深蹲');
    expect(lastWorkout(records, '2026-12-01'), isEmpty);
  });

  test('parseBackup 校验格式', () {
    expect(() => parseBackup('not json'), throwsFormatException);
    expect(() => parseBackup('[]'), throwsFormatException);
    expect(() => parseBackup('{}'), throwsFormatException);
    final data = parseBackup('''
      {
        "2026-12-20": {
          "title": "胸",
          "note": "状态不错",
          "exercises": [{"name": "卧推", "weight": "45", "sets": "4", "reps": "8"}]
        },
        "坏键": {"title": "x"},
        "2026-12-21": "坏值"
      }
    ''');
    expect(data.keys.toList(), ['2026-12-20']);
    expect((data['2026-12-20']['exercises'] as List).length, 1);
  });

  test('actionChips 固定项在前、历史项在后并去重', () {
    final out = actionChips(
      ['杠铃卧推', '深蹲', '杠铃卧推', '  '],
      ['深蹲', '引体向上', '卧推', '划船'],
      ['卧推', ' '],
      historyLimit: 2,
    );
    expect(out, ['杠铃卧推', '深蹲', '引体向上', '划船']);
  });
}
