part of 'main.dart';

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
                  const SizedBox(height: 12),
                  Container(
                    decoration: cardDecoration(c),
                    child: Column(
                      children: [
                        _actionRow(
                          context,
                          icon: Icons.upload_outlined,
                          title: '导出备份',
                          subtitle: '把全部记录存成一个 JSON 文件',
                          onTap: () => _exportBackup(context),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(height: 1, color: c.border),
                        ),
                        _actionRow(
                          context,
                          icon: Icons.download_outlined,
                          title: '从备份恢复',
                          subtitle: '读取备份文件并覆盖当前记录',
                          onTap: () => _importBackup(context),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(height: 1, color: c.border),
                        ),
                        _actionRow(
                          context,
                          icon: Icons.info_outline,
                          title: '关于',
                          subtitle: '版本 ${app.appVersion.isEmpty ? '1.0' : app.appVersion} · GitHub',
                          onTap: () => _about(context),
                        ),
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

  Widget _actionRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final c = app.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            SizedBox(width: 28, height: 28, child: Icon(icon, size: 24, color: c.text)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(color: c.text, fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: c.sub, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 24, color: c.sub),
          ],
        ),
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final res = await NativeBridge.exportBackup();
    if (!context.mounted) return;
    if (res == true) {
      showToast(context, '已导出备份');
    } else if (res == false) {
      showToast(context, '导出失败');
    }
  }

  Future<void> _importBackup(BuildContext context) async {
    final text = await NativeBridge.importBackup();
    if (!context.mounted || text == null) return;
    Map<String, dynamic> data;
    try {
      data = parseBackup(text);
    } on FormatException catch (e) {
      showToast(context, '备份文件不对：${e.message}');
      return;
    }
    final c = app.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text('恢复备份？', style: TextStyle(color: c.text)),
        content: Text(
          '备份里有 ${data.length} 天的记录，恢复会覆盖当前 ${app.records.length} 天的记录',
          style: TextStyle(color: c.sub),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('取消', style: TextStyle(color: c.sub)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('恢复', style: TextStyle(color: c.primary)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final saved = await app.replaceAll(data);
    if (!context.mounted) return;
    showToast(context, saved ? '已恢复 ${data.length} 天的记录' : '恢复失败，请重试');
  }

  void _about(BuildContext context) {
    final c = app.colors;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        title: Text('训记', style: TextStyle(color: c.text)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('版本 ${app.appVersion.isEmpty ? '1.0' : app.appVersion}',
                style: TextStyle(color: c.text, fontSize: 14)),
            const SizedBox(height: 6),
            Text('本地训练日记，数据只存在这台手机上。', style: TextStyle(color: c.sub, fontSize: 13)),
            const SizedBox(height: 6),
            Text('github.com/w41d/xunji', style: TextStyle(color: c.sub, fontSize: 13)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('关闭', style: TextStyle(color: c.sub)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              NativeBridge.openUrl('https://github.com/w41d/xunji');
            },
            child: Text('打开 GitHub', style: TextStyle(color: c.primary)),
          ),
        ],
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

