import 'package:flutter/material.dart';

import '../game_state.dart';
import '../theme.dart';
import '../widgets/stat_bar.dart';
import '../widgets/system_window.dart';

class PenaltyScreen extends StatelessWidget {
  final GameState state;
  const PenaltyScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = state;
        final active = s.penaltyActive;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            AppearAnim(
              child: SystemWindow(
                title: 'ШТРАФНАЯ ЗОНА',
                color: active ? SysColors.red : SysColors.blue,
                child: active ? _active(s) : _clear(),
              ),
            ),
            const SizedBox(height: 16),
            AppearAnim(
              delay: const Duration(milliseconds: 120),
              child: SystemWindow(
                title: 'ПРАВИЛА',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _rule('Не выполнил задания дня: теряешь половину их награды в XP.'),
                    _rule('Пропустил день целиком: минус 40 XP за каждый день.'),
                    _rule('Система назначает штрафное задание. Выполни его, чтобы снять штраф.'),
                    _rule('Невыполненный штраф к следующему дню: ещё минус 30 XP.'),
                    _rule('Серия дней сбрасывается. Уровень никогда не понижается.'),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _rule(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text('> $t', style: sysText(size: 13, height: 1.3)),
      );

  Widget _clear() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Нарушений нет.',
          textAlign: TextAlign.center,
          style: sysText(size: 18, bold: true, color: SysColors.cyan),
        ),
        const SizedBox(height: 8),
        Text(
          'Штрафное задание не назначено. Выполняй задания дня, чтобы так и оставалось.',
          textAlign: TextAlign.center,
          style: sysText(size: 13, color: SysColors.textDim, glow: 0, height: 1.3),
        ),
      ],
    );
  }

  Widget _active(GameState s) {
    final u = s.penaltyUnit.isEmpty ? '' : ' ${s.penaltyUnit}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '[!] Ты нарушил условия Системы.',
          textAlign: TextAlign.center,
          style: sysText(size: 14, color: SysColors.red),
        ),
        const SizedBox(height: 12),
        Text('ШТРАФНОЕ ЗАДАНИЕ', style: sysText(size: 11, color: SysColors.textDim, glow: 0)),
        const SizedBox(height: 4),
        Text(s.penaltyTitle, style: sysText(size: 18, bold: true, color: SysColors.red)),
        const SizedBox(height: 4),
        Text(
          '[${s.penaltyProgress}/${s.penaltyTarget}$u]',
          style: sysText(size: 15, color: SysColors.red),
        ),
        const SizedBox(height: 8),
        NeonBar(
          value: s.penaltyTarget == 0 ? 0.0 : s.penaltyProgress / s.penaltyTarget,
          color: SysColors.red,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SysButton(
                label: '',
                icon: Icons.remove,
                color: SysColors.red,
                onTap: () => s.penaltyBump(-1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SysButton(
                label: '',
                icon: Icons.add,
                color: SysColors.red,
                onTap: () => s.penaltyBump(1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: SysButton(
                label: 'ВЫПОЛНЕНО',
                icon: Icons.check,
                color: SysColors.red,
                filled: true,
                onTap: s.penaltyComplete,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Пока штраф активен, HP снижено. Не выполнишь до завтра, потеряешь ещё XP.',
          textAlign: TextAlign.center,
          style: sysText(size: 12, color: SysColors.red, height: 1.3),
        ),
      ],
    );
  }
}
