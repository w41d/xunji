part of 'main.dart';

// ---------------------------------------------------------------- search page

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController ctrl = TextEditingController();
  String query = '';

  @override
  void initState() {
    super.initState();
    ctrl.addListener(() {
      if (ctrl.text != query) setState(() => query = ctrl.text);
    });
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  bool _match(String k, Map<String, dynamic> day, String q) {
    if (k.contains(q)) return true;
    final title = (day['title'] ?? '').toString();
    final note = (day['note'] ?? '').toString();
    if (title.toLowerCase().contains(q) || note.toLowerCase().contains(q)) return true;
    final exs = day['exercises'];
    if (exs is List) {
      for (final e in exs) {
        if (e is Map && (e['name'] ?? '').toString().toLowerCase().contains(q)) return true;
      }
    }
    return false;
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
    final q = query.trim().toLowerCase();
    final all = app.records.keys.toList()..sort((a, b) => b.compareTo(a));
    final hits = <String>[];
    if (q.isNotEmpty) {
      for (final k in all) {
        final day = app.getDay(k);
        if (day != null && _match(k, day, q)) hits.add(k);
      }
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusStyle,
      child: Scaffold(
        backgroundColor: c.bg,
        body: Column(
          children: [
            HeaderBar(
              title: '搜索记录',
              onBack: () => Navigator.of(context).pop(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: TextField(
                controller: ctrl,
                autofocus: true,
                style: TextStyle(color: c.text, fontSize: 15),
                decoration: InputDecoration(
                  hintText: '日期、标题、动作名或备注',
                  hintStyle: TextStyle(color: c.sub, fontSize: 14),
                  prefixIcon: Icon(Icons.search, size: 20, color: c.sub),
                  suffixIcon: query.isEmpty
                      ? null
                      : InkWell(
                          onTap: () => ctrl.clear(),
                          child: Icon(Icons.close, size: 18, color: c.sub),
                        ),
                  filled: true,
                  fillColor: c.card,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(c.radiusField),
                    borderSide: c.cardBorder == Colors.transparent
                        ? BorderSide.none
                        : BorderSide(color: c.cardBorder, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(c.radiusField),
                    borderSide: BorderSide(color: c.primary, width: 1.4),
                  ),
                ),
              ),
            ),
            Expanded(
              child: q.isEmpty
                  ? Center(
                      child: Text(
                        '输入关键词查找以前的记录',
                        style: TextStyle(color: c.sub, fontSize: 14),
                      ),
                    )
                  : hits.isEmpty
                      ? Center(
                          child: Text(
                            '没有找到相关记录',
                            style: TextStyle(color: c.sub, fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                          itemCount: hits.length,
                          itemBuilder: (ctx, i) => _buildHit(context, hits[i]),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHit(BuildContext context, String k) {
    final c = app.colors;
    final day = app.getDay(k) ?? <String, dynamic>{};
    final title = (day['title'] ?? '').toString();
    final note = (day['note'] ?? '').toString();
    final exs = day['exercises'];
    final names = <String>[];
    if (exs is List) {
      for (final e in exs) {
        if (e is Map) {
          final n = (e['name'] ?? '').toString().trim();
          if (n.isNotEmpty) names.add(n);
        }
      }
    }
    final sub = <String>[];
    if (names.isNotEmpty) sub.add(names.join('、'));
    if (note.isNotEmpty) sub.add(note.replaceAll('\n', ' '));
    final subText = sub.join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DayPage(dateKey: k)),
          );
          if (mounted) setState(() {});
        },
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
                  style: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (subText.isNotEmpty)
                Text(
                  subText.length > 60 ? '${subText.substring(0, 60)}…' : subText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.sub, fontSize: 12),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
