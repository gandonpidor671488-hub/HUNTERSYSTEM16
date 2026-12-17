import 'package:flutter/material.dart';

import '../theme.dart';

/// Тёмный фон с лёгкой сеткой.
class SystemBackground extends StatelessWidget {
  final Widget child;
  const SystemBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.6),
          radius: 1.3,
          colors: [Color(0xFF0A1B30), Color(0xFF04070D)],
        ),
      ),
      child: CustomPaint(painter: _GridPainter(), child: child),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = SysColors.blue.withOpacity(0.045)
      ..strokeWidth = 1;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Окно Системы: тонкая светящаяся рамка, уголки, заголовок в скобках.
class SystemWindow extends StatelessWidget {
  final String? title;
  final Widget child;
  final Color color;
  final double titleSize;
  final EdgeInsets padding;

  const SystemWindow({
    super.key,
    this.title,
    required this.child,
    this.color = SysColors.blue,
    this.titleSize = 16,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xCC071423),
        border: Border.all(color: color.withOpacity(0.9), width: 1.2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.35), blurRadius: 18)],
      ),
      child: CustomPaint(
        foregroundPainter: _CornerPainter(color),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Text(
                  '[$title]',
                  textAlign: TextAlign.center,
                  style: sysText(
                    size: titleSize,
                    color: color,
                    bold: true,
                    glow: 12,
                    spacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0), color, color.withOpacity(0)],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  _CornerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const len = 16.0;
    final glow = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.square;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, 0)
      ..lineTo(len, 0)
      ..moveTo(w - len, 0)
      ..lineTo(w, 0)
      ..lineTo(w, len)
      ..moveTo(w, h - len)
      ..lineTo(w, h)
      ..lineTo(w - len, h)
      ..moveTo(len, h)
      ..lineTo(0, h)
      ..lineTo(0, h - len);
    canvas.drawPath(path, glow);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Плавное появление с лёгким мерцанием.
class AppearAnim extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const AppearAnim({super.key, required this.child, this.delay = Duration.zero});

  @override
  State<AppearAnim> createState() => _AppearAnimState();
}

class _AppearAnimState extends State<AppearAnim>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: 0.7), weight: 20),
    TweenSequenceItem(tween: Tween<double>(begin: 0.7, end: 0.35), weight: 10),
    TweenSequenceItem(tween: Tween<double>(begin: 0.35, end: 0.95), weight: 20),
    TweenSequenceItem(tween: Tween<double>(begin: 0.95, end: 0.8), weight: 10),
    TweenSequenceItem(tween: Tween<double>(begin: 0.8, end: 1.0), weight: 40),
  ]).animate(_c);

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _c.value) * 10),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Кнопка в стиле Системы.
class SysButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final bool filled;
  final IconData? icon;
  final bool compact;

  const SysButton({
    super.key,
    required this.label,
    this.onTap,
    this.color = SysColors.blue,
    this.filled = false,
    this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1.0,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 18,
            vertical: compact ? 7 : 11,
          ),
          decoration: BoxDecoration(
            color: filled ? color.withOpacity(0.18) : Colors.transparent,
            border: Border.all(color: color, width: 1.1),
            boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) Icon(icon, size: compact ? 18 : 16, color: color),
              if (icon != null && label.isNotEmpty) const SizedBox(width: 6),
              if (label.isNotEmpty)
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: sysText(
                      size: compact ? 12 : 14,
                      color: color,
                      bold: true,
                      glow: 6,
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
