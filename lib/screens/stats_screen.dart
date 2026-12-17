import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/system_window.dart';

class StatsScreen extends StatelessWidget {
  final GameState state;
  const StatsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = state;
        final vals = s.lastDaysXp(14);
        final labels = s.lastDaysLabels(14);
        final total = vals.fold<int>(0, (a, b) => a + b);
        final maxV = vals.fold<int>(0, (a, b) => math.max(a, b));
        final history = s.log.take(30).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            AppearAnim(
              child: SystemWindow(
                title: 'СТАТИСТИКА',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'XP ПО ДНЯМ (14 ДНЕЙ)',
                      textAlign: TextAlign.center,
                      style: sysText(size: 12, color: SysColors.textDim, glow: 0, spacing: 1.5),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'макс: $maxV',
                        style: sysText(size: 10, color: SysColors.textDim, glow: 0),
                      ),
                    ),
                    SizedBox(
                      height: 140,
                      width: double.infinity,
                      child: CustomPaint(painter: _XpChartPainter(vals)),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        for (final l in labels)
                          Expanded(
                            child: Text(
                              l,
                              textAlign: TextAlign.center,
                              style: sysText(size: 9, color: SysColors.textDim, glow: 0, spacing: 0),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _line('XP за 14 дней', '$total'),
                    _line('Заданий выполнено всего', '${s.totalDone}'),
                    _line('Лучшая серия', '${s.bestStreak} дн.'),
                    _line('Рейдов выполнено', '${s.raidsWon}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppearAnim(
              delay: const Duration(milliseconds: 120),
              child: SystemWindow(
                title: 'ИСТОРИЯ',
                child: history.isEmpty
                    ? Text(
                        'Пока пусто. Выполни первое задание.',
                        textAlign: TextAlign.center,
                        style: sysText(size: 13, color: SysColors.textDim, glow: 0),
                      )
                    : Column(
                        children: [
                          for (final e in history)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 52,
                                    child: Text(
                                      shortDate(e['d'] as String),
                                      style: sysText(size: 12, color: SysColors.textDim, glow: 0),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      e['t'] as String,
                                      style: sysText(size: 13, glow: 0),
                                    ),
                                  ),
                                  Text(
                                    '+${e['xp']} XP',
                                    style: sysText(size: 13, color: SysColors.cyan),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _line(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(a, style: sysText(size: 13, color: SysColors.textDim, glow: 0)),
            Text(b, style: sysText(size: 14, bold: true)),
          ],
        ),
      );
}

class _XpChartPainter extends CustomPainter {
  final List<int> values;
  _XpChartPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final n = values.length;
    if (n == 0) return;
    final maxV = math.max(50, values.fold<int>(0, (a, b) => math.max(a, b)));
    final cell = size.width / n;

    final grid = Paint()
      ..color = SysColors.blue.withOpacity(0.15)
      ..strokeWidth = 1;
    for (int i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final pts = <Offset>[
      for (int i = 0; i < n; i++)
        Offset(
          cell * (i + 0.5),
          size.height - (values[i] / maxV) * (size.height - 10) - 5,
        ),
    ];

    final fill = Path()..moveTo(pts.first.dx, size.height);
    for (final p in pts) {
      fill.lineTo(p.dx, p.dy);
    }
    fill
      ..lineTo(pts.last.dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            SysColors.blue.withOpacity(0.35),
            SysColors.blue.withOpacity(0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      line.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = SysColors.blue.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = SysColors.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final dot = Paint()..color = SysColors.cyan;
    for (final p in pts) {
      canvas.drawCircle(p, 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _XpChartPainter oldDelegate) => true;
}
