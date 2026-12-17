import 'package:flutter/material.dart';

import '../theme.dart';
import 'system_window.dart';
import 'typewriter.dart';

/// Окно Системы: «новое задание», «задание выполнено», «LEVEL UP» и т. д.
Future<void> showSystemPopup(
  BuildContext context, {
  required String title,
  required List<String> lines,
  Color color = SysColors.blue,
  bool flash = false,
  bool big = false,
  String button = 'ПРИНЯТЬ',
  bool sound = true,
}) {
  playSfx(sound, strong: true);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'system',
    barrierColor: Colors.black.withOpacity(0.78),
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, a1, a2) => _PopupBody(
      title: title,
      lines: lines,
      color: color,
      flash: flash,
      big: big,
      button: button,
    ),
    transitionBuilder: (ctx, anim, a2, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _PopupBody extends StatefulWidget {
  final String title;
  final List<String> lines;
  final Color color;
  final bool flash;
  final bool big;
  final String button;

  const _PopupBody({
    required this.title,
    required this.lines,
    required this.color,
    required this.flash,
    required this.big,
    required this.button,
  });

  @override
  State<_PopupBody> createState() => _PopupBodyState();
}

class _PopupBodyState extends State<_PopupBody> {
  int _line = 0;

  TextStyle get _lineStyle => sysText(size: 15, height: 1.3);

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final children = <Widget>[];
    for (int i = 0; i < w.lines.length; i++) {
      if (i < _line) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(w.lines[i], textAlign: TextAlign.center, style: _lineStyle),
        ));
      } else if (i == _line) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Typewriter(
            key: ValueKey('line$i'),
            text: w.lines[i],
            style: _lineStyle,
            align: TextAlign.center,
            onDone: () {
              if (mounted) setState(() => _line = i + 1);
            },
          ),
        ));
      } else {
        // Строки, которые ещё не напечатаны, резервируют место.
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Opacity(
            opacity: 0.0,
            child: Text(w.lines[i], textAlign: TextAlign.center, style: _lineStyle),
          ),
        ));
      }
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SystemWindow(
                  title: w.title,
                  color: w.color,
                  titleSize: w.big ? 30 : 17,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...children,
                      const SizedBox(height: 14),
                      SysButton(
                        label: '[ ${w.button} ]',
                        color: w.color,
                        filled: true,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (w.flash)
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 1.0, end: 0.0),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOut,
                  builder: (context, v, _) =>
                      Container(color: Colors.white.withOpacity(0.9 * v)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Диалог-окно с произвольным содержимым (для форм и подтверждений).
Future<T?> showSysDialog<T>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext ctx) builder,
  Color color = SysColors.blue,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.78),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        child: SystemWindow(title: title, color: color, child: builder(ctx)),
      ),
    ),
  );
}

Future<bool> sysConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String yes = 'ДА',
  String no = 'ОТМЕНА',
  Color color = SysColors.blue,
}) async {
  final r = await showSysDialog<bool>(
    context,
    title: title,
    color: color,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(message, textAlign: TextAlign.center, style: sysText(size: 14, height: 1.3)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SysButton(
                label: no,
                color: SysColors.textDim,
                onTap: () => Navigator.of(ctx).pop(false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SysButton(
                label: yes,
                color: color,
                filled: true,
                onTap: () => Navigator.of(ctx).pop(true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return r ?? false;
}
