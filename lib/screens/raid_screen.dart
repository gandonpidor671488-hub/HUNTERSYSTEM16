import 'package:flutter/material.dart';

import '../game_state.dart';
import '../theme.dart';
import '../widgets/stat_bar.dart';
import '../widgets/system_window.dart';

class RaidScreen extends StatelessWidget {
  final GameState state;
  const RaidScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = state;
        final trainT = s.raidTrainTarget;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            AppearAnim(
              child: SystemWindow(
                title: 'РЕЙД',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'НЕДЕЛЬНЫЙ РЕЙД',
                      textAlign: TextAlign.center,
                      style: sysText(size: 18, bold: true, color: SysColors.cyan, glow: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.raidClaimed
                          ? 'РЕЙД ВЫПОЛНЕН. Награда получена.'
                          : 'Осталось дней: ${s.raidDaysLeft}',
                      textAlign: TextAlign.center,
                      style: sysText(size: 13, color: SysColors.textDim, glow: 0),
                    ),
                    const SizedBox(height: 12),
                    BarRow(
                      label: 'Тренировки недели',
                      valueText: '${s.weekTrain > trainT ? trainT : s.weekTrain} / $trainT',
                      ratio: trainT == 0 ? 1.0 : s.weekTrain / trainT,
                    ),
                    BarRow(
                      label: 'Дни с чтением',
                      valueText:
                          '${s.weekRead > GameState.raidReadTarget ? GameState.raidReadTarget : s.weekRead} / ${GameState.raidReadTarget}',
                      ratio: s.weekRead / GameState.raidReadTarget,
                    ),
                    BarRow(
                      label: 'Дни со всеми заданиями',
                      valueText:
                          '${s.weekFull > GameState.raidFullTarget ? GameState.raidFullTarget : s.weekFull} / ${GameState.raidFullTarget}',
                      ratio: s.weekFull / GameState.raidFullTarget,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'НАГРАДА: +${GameState.raidRewardXp} XP и +1 ко всем характеристикам',
                      textAlign: TextAlign.center,
                      style: sysText(size: 13, height: 1.3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppearAnim(
              delay: const Duration(milliseconds: 120),
              child: SystemWindow(
                title: 'ИТОГИ',
                child: Text(
                  'Рейдов выполнено: ${s.raidsWon}\n'
                  'Цель по тренировкам равна числу дней тренировок в настройках.',
                  style: sysText(size: 13, height: 1.4),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
