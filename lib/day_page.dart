part of 'main.dart';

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
  bool _dirty = false;
  bool _saving = false;
  String _initial = '';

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
    titleCtrl.addListener(_onEdit);
    noteCtrl.addListener(_onEdit);
    for (final r in rows) {
      _attach(r);
    }
    _initial = _snapshot();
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

  void _attach(ExControllers r) {
    r.name.addListener(_onEdit);
    r.weight.addListener(_onEdit);
    r.sets.addListener(_onEdit);
    r.reps.addListener(_onEdit);
  }

  String _snapshot() {
    final b = StringBuffer('${titleCtrl.text}\u0001${noteCtrl.text}');
    for (final r in rows) {
      b.write('\u0002${r.name.text}\u0003${r.weight.text}\u0003${r.sets.text}\u0003${r.reps.text}');
    }
    return b.toString();
  }

  void _onEdit() {
    final d = _snapshot() != _initial;
    if (d != _dirty && mounted) {
      setState(() => _dirty = d);
    }
  }

  void _recheck() {
    final d = _snapshot() != _initial;
    if (d != _dirty) setState(() => _dirty = d);
  }

  /// 关掉未保存提示后安全离开页面。
  void _leave([Object? result]) {
    setState(() => _dirty = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(result);
    });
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
    final suggestions = actionChips(
      app.quickActions,
      historyActions(app.records, excludeKey: widget.dateKey),
      rows.map((r) => r.name.text),
    );
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await _confirmDiscard(context);
        if (leave == true && mounted) _leave();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: statusStyle,
        child: Scaffold(
          backgroundColor: c.bg,
          body: Column(
            children: [
              HeaderBar(
                title: prettyDate(widget.dateKey),
                onBack: () => Navigator.of(context).maybePop(),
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
                      const SectionLabel('今天练了什么'),
                      _field(titleCtrl, '例如：胸 + 三头 / 腿部日', false, fontSize: 16),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '动作（动作名 · 重量kg · 组 · 次）',
                                style: TextStyle(color: c.sub, fontSize: 13),
                              ),
                            ),
                            InkWell(
                              onTap: _copyLast,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                child: Text(
                                  '复制上次',
                                  style: TextStyle(color: c.primary, fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          for (int i = 0; i < rows.length; i++) _buildExRow(i),
                        ],
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () {
                          setState(() {
                            final r = ExControllers();
                            _attach(r);
                            rows.add(r);
                          });
                          _recheck();
                        },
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
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '常用动作（点一下添加，长按固定 / 移除）',
                                style: TextStyle(color: c.sub, fontSize: 12),
                              ),
                            ),
                            InkWell(
                              onTap: _addQuickActionDialog,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                child: Text(
                                  '＋ 自定义',
                                  style: TextStyle(color: c.primary, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (suggestions.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final n in suggestions)
                              _actionChip(n, pinned: app.quickActions.contains(n)),
                          ],
                        ),
                      const SectionLabel('日记 / 备注'),
                      _field(noteCtrl, '今天的状态、感受、下次要注意什么…', true, minLines: 4, fontSize: 15),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                child: InkWell(
                  onTap: _saving ? null : _save,
                  borderRadius: BorderRadius.circular(c.radiusButton),
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _saving ? c.primary.withValues(alpha: 0.6) : c.primary,
                      borderRadius: BorderRadius.circular(c.radiusButton),
                    ),
                    child: Text(
                      _saving ? '保存中…' : '保存',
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
          Expanded(flex: 26, child: _miniField(r.name, '动作名')),
          const SizedBox(width: 4),
          Expanded(flex: 11, child: _miniField(r.weight, 'kg', kind: _FieldKind.decimal)),
          const SizedBox(width: 4),
          Expanded(flex: 9, child: _miniField(r.sets, '组', kind: _FieldKind.int3)),
          const SizedBox(width: 4),
          Expanded(flex: 9, child: _miniField(r.reps, '次', kind: _FieldKind.int3)),
          InkWell(
            onTap: () {
              setState(() {
                rows.removeAt(i);
                r.dispose();
              });
              _recheck();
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

  Widget _miniField(TextEditingController ctrl, String hint, {_FieldKind kind = _FieldKind.text}) {
    final c = app.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(c.radiusField),
      borderSide: c.cardBorder == Colors.transparent
          ? BorderSide.none
          : BorderSide(color: c.cardBorder, width: 1),
    );
    final keyboardType = switch (kind) {
      _FieldKind.text => TextInputType.text,
      _FieldKind.decimal => const TextInputType.numberWithOptions(decimal: true),
      _FieldKind.int3 => TextInputType.number,
    };
    final formatters = switch (kind) {
      _FieldKind.text => const <TextInputFormatter>[],
      _FieldKind.decimal => <TextInputFormatter>[_PatternFormatter(RegExp(r'^\d{0,4}(\.\d{0,2})?$'))],
      _FieldKind.int3 => <TextInputFormatter>[_PatternFormatter(RegExp(r'^\d{0,3}$'))],
    };
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      inputFormatters: formatters,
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

  Map<String, dynamic> _collect() {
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
    return {'title': title, 'note': note, 'exercises': exs};
  }

  Future<void> _save() async {
    if (_saving) return;
    final data = _collect();
    final empty = (data['title'] as String).isEmpty &&
        (data['note'] as String).isEmpty &&
        (data['exercises'] as List).isEmpty;
    if (empty) {
      if (existed) {
        final del = await _askDeleteBecauseEmpty(context);
        if (del == true && mounted) {
          await _deleteAndLeave();
        }
        return;
      }
      showToast(context, '空的，没有保存');
      _leave();
      return;
    }
    setState(() => _saving = true);
    final ok = await app.putDay(widget.dateKey, data);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!ok) {
      showToast(context, '保存失败，请重试');
      return;
    }
    showToast(context, '已保存');
    _leave('saved');
  }

  Future<void> _deleteAndLeave() async {
    final day = app.getDay(widget.dateKey);
    final ok = await app.removeDay(widget.dateKey);
    if (!mounted) return;
    if (!ok) {
      showToast(context, '删除失败，请重试');
      return;
    }
    _leave({'deleted': widget.dateKey, 'day': day});
  }

  void _applyActionName(String name) {
    setState(() {
      if (rows.isNotEmpty && rows.last.isEmpty) {
        rows.last.name.text = name;
      } else {
        final r = ExControllers(n: name);
        _attach(r);
        rows.add(r);
      }
    });
    _recheck();
  }

  Widget _actionChip(String n, {required bool pinned}) {
    final c = app.colors;
    final borderColor = pinned ? c.primary : c.cardBorder;
    return InkWell(
      onTap: () => _applyActionName(n),
      onLongPress: () => _manageChip(n, pinned: pinned),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(16),
          border: borderColor == Colors.transparent ? null : Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pinned)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text('★', style: TextStyle(color: c.primary, fontSize: 11)),
              ),
            Text(n, style: TextStyle(color: c.text, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Future<void> _addQuickActionDialog() async {
    final c = app.colors;
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text('添加常用动作', style: TextStyle(color: c.text, fontSize: 18)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 20,
          style: TextStyle(color: c.text, fontSize: 15),
          decoration: InputDecoration(
            hintText: '动作名，比如：杠铃卧推',
            hintStyle: TextStyle(color: c.sub, fontSize: 14),
            counterStyle: TextStyle(color: c.sub, fontSize: 11),
            filled: true,
            fillColor: c.bg,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(c.radiusField),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('取消', style: TextStyle(color: c.sub)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: Text('添加', style: TextStyle(color: c.primary)),
          ),
        ],
      ),
    );
    final t = (name ?? '').trim();
    if (t.isEmpty || !mounted) return;
    if (app.quickActions.contains(t)) {
      showToast(context, '「$t」已经在常用动作里了');
      return;
    }
    final ok = await app.addQuickAction(t);
    if (!mounted) return;
    if (ok) showToast(context, '已添加常用动作「$t」');
  }

  Future<void> _manageChip(String n, {required bool pinned}) async {
    final c = app.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text(pinned ? '移除常用动作？' : '固定到常用动作？', style: TextStyle(color: c.text, fontSize: 18)),
        content: Text(
          pinned ? '「$n」会从常用动作里移除，之后仍可能出现在历史推荐里' : '「$n」会一直显示在常用动作里',
          style: TextStyle(color: c.sub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('取消', style: TextStyle(color: c.sub)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(pinned ? '移除' : '固定', style: TextStyle(color: c.primary)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (pinned) {
      await app.removeQuickAction(n);
      if (mounted) showToast(context, '已移除「$n」');
    } else {
      await app.addQuickAction(n);
      if (mounted) showToast(context, '已固定「$n」');
    }
  }

  Future<void> _copyLast() async {
    final last = lastWorkout(app.records, widget.dateKey);
    if (last.isEmpty) {
      showToast(context, '没有找到更早的训练记录');
      return;
    }
    final hasContent = rows.any((r) => !r.isEmpty);
    if (hasContent) {
      final c = app.colors;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: c.card,
          surfaceTintColor: Colors.transparent,
          title: Text('用上次的动作替换当前列表？', style: TextStyle(color: c.text, fontSize: 18)),
          content: Text('当前已经填写的动作会被覆盖', style: TextStyle(color: c.sub)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('取消', style: TextStyle(color: c.sub)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text('替换', style: TextStyle(color: c.primary)),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() {
      for (final r in rows) {
        r.dispose();
      }
      rows.clear();
      for (final e in last) {
        final r = ExControllers(
          n: e['name'] ?? '',
          w: e['weight'] ?? '',
          s: e['sets'] ?? '',
          r: e['reps'] ?? '',
        );
        _attach(r);
        rows.add(r);
      }
      if (rows.isEmpty) rows.add(ExControllers());
    });
    _recheck();
    showToast(context, '已复制上次的 ${last.length} 个动作');
  }

  Future<bool?> _confirmDiscard(BuildContext context) {
    final c = app.colors;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text('放弃修改？', style: TextStyle(color: c.text)),
        content: Text('刚才的改动还没保存', style: TextStyle(color: c.sub)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('继续编辑', style: TextStyle(color: c.primary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('放弃', style: TextStyle(color: c.sub)),
          ),
        ],
      ),
    );
  }

  Future<bool?> _askDeleteBecauseEmpty(BuildContext context) {
    final c = app.colors;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text('要删除这天的记录吗？', style: TextStyle(color: c.text)),
        content: Text('标题、动作和备注都清空了，保存会删掉原来这天的记录', style: TextStyle(color: c.sub)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('取消', style: TextStyle(color: c.sub)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('删除', style: TextStyle(color: c.primary)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final c = app.colors;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text('删除这天的记录？', style: TextStyle(color: c.text)),
        content: Text('删除后可以在首页点「撤销」恢复', style: TextStyle(color: c.sub)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('取消', style: TextStyle(color: c.sub)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _deleteAndLeave();
            },
            child: Text('删除', style: TextStyle(color: c.primary)),
          ),
        ],
      ),
    );
  }
}

enum _FieldKind { text, decimal, int3 }

class _PatternFormatter extends TextInputFormatter {
  final RegExp pattern;
  const _PatternFormatter(this.pattern);

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty || pattern.hasMatch(newValue.text)) return newValue;
    return oldValue;
  }
}
