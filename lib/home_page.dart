part of 'main.dart';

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

  void _shiftMonth(int delta) {
    setState(() => shown = DateTime(shown.year, shown.month + delta, 1));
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
    final summary = monthSummary(app.records, prefix);
    final isCurrentMonth = year == now.year && month == now.month;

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
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SearchPage()),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Icon(Icons.search, size: 22, color: c.headerText),
                  ),
                ),
                const SizedBox(width: 4),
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
                    if (app.loadWarning != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                          decoration: BoxDecoration(
                            color: c.primaryContainer,
                            borderRadius: BorderRadius.circular(c.radiusCard),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  app.loadWarning!,
                                  style: TextStyle(color: c.text, fontSize: 13, height: 1.4),
                                ),
                              ),
                              TextButton(
                                onPressed: () => app.dismissWarning(),
                                child: Text('知道了', style: TextStyle(color: c.primary, fontSize: 13)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragEnd: (details) {
                        final v = details.primaryVelocity ?? 0;
                        if (v < -250) {
                          _shiftMonth(1);
                        } else if (v > 250) {
                          _shiftMonth(-1);
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () => _shiftMonth(-1),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    child: Text('‹', style: TextStyle(color: c.primary, fontSize: 26)),
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '$year年$month月',
                                          style: TextStyle(
                                            color: c.text,
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (!isCurrentMonth) ...[
                                          const SizedBox(width: 8),
                                          InkWell(
                                            onTap: () => setState(() => shown = DateTime(now.year, now.month, 1)),
                                            borderRadius: BorderRadius.circular(12),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: c.primaryContainer,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                '回今天',
                                                style: TextStyle(color: c.primary, fontSize: 12),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => _shiftMonth(1),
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
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                      child: Row(
                        children: [
                          Text('本月记录', style: TextStyle(color: c.sub, fontSize: 13)),
                          const Spacer(),
                          if (keys.isNotEmpty)
                            Text(
                              '练了 ${summary['days']} 天'
                              '${(summary['volume'] ?? 0) > 0 ? ' · ${formatVolume(summary['volume']!)} kg' : ''}',
                              style: TextStyle(color: c.sub, fontSize: 12),
                            ),
                        ],
                      ),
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
    final vol = dayVolume(day);
    final parts = <String>[];
    if (exCount > 0) parts.add('$exCount 个动作');
    if (vol > 0) parts.add('${formatVolume(vol)} kg');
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

  Future<void> _openDay(String k) async {
    final res = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DayPage(dateKey: k)),
    );
    if (!mounted) return;
    if (res is Map && res['deleted'] != null) {
      final key = res['deleted'].toString();
      final day = res['day'];
      showToast(
        context,
        '已删除 ${prettyDate(key)}',
        actionLabel: '撤销',
        onAction: () async {
          if (day is! Map) return;
          final ok = await app.putDay(key, day.map((a, b) => MapEntry(a.toString(), b)));
          if (!ok && mounted) showToast(context, '恢复失败，请重试');
        },
      );
    }
  }
}
