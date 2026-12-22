part of 'main.dart';

// ---------------------------------------------------------------- helpers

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

// 屏幕下方只显示一行文字的轻提示，不带背景框。可带一个操作文字（如「撤销」）。
OverlayEntry? _activeToast;

void showToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  int durationMs = 1200,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _activeToast?.remove();
  _activeToast = null;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      message: message,
      actionLabel: actionLabel,
      durationMs: actionLabel != null ? 3200 : durationMs,
      onAction: () {
        if (_activeToast == entry) _activeToast = null;
        if (entry.mounted) entry.remove();
        onAction?.call();
      },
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
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDone;
  final int durationMs;
  const _Toast({
    required this.message,
    required this.onDone,
    this.actionLabel,
    this.onAction,
    this.durationMs = 1200,
  });

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _ac.forward();
    Future.delayed(Duration(milliseconds: widget.durationMs), () async {
      if (!mounted || _closed) return;
      _closed = true;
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
    final text = Text(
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
    );
    final content = widget.actionLabel == null
        ? text
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _closed = true;
              widget.onAction?.call();
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                text,
                const SizedBox(width: 10),
                Text(
                  widget.actionLabel!,
                  style: TextStyle(
                    color: c.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.none,
                    shadows: [
                      Shadow(color: c.bg, blurRadius: 10),
                      Shadow(color: c.bg, blurRadius: 10),
                    ],
                  ),
                ),
              ],
            ),
          );
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottom + 56,
      child: IgnorePointer(
        ignoring: widget.actionLabel == null,
        child: Center(
          child: FadeTransition(opacity: _ac, child: content),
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
