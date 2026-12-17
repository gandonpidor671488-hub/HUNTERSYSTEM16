import 'package:flutter/material.dart';

import '../game_data.dart';
import '../game_state.dart';
import '../theme.dart';
import '../widgets/popups.dart';
import '../widgets/stat_bar.dart';
import '../widgets/system_window.dart';

class StatusScreen extends StatelessWidget {
  final GameState state;
  const StatusScreen({super.key, required this.state});

  Future<void> _pickTitle(BuildContext context) async {
    await showSysDialog<void>(
      context,
      title: 'ТИТУЛЫ',
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final id in state.titles)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SysButton(
                label: titleById(id).name,
                filled: id == state.activeTitle,
                onTap: () {
                  state.setActiveTitle(id);
                  Navigator.of(ctx).pop();
                },
              ),
            ),
          const SizedBox(height: 4),
          Text(
            'Новые титулы открываются за достижения.',
            textAlign: TextAlign.center,
            style: sysText(size: 12, color: SysColors.textDim, glow: 0),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = state;
        int maxStat = 50;
        for (final k in statKeys) {
          if (s.stat(k) > maxStat) maxStat = s.stat(k);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            AppearAnim(
              child: SystemWindow(
                title: 'СТАТУС',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ИМЯ', style: sysText(size: 11, color: SysColors.textDim, glow: 0)),
                              Text(s.name, style: sysText(size: 20, bold: true)),
                              const SizedBox(height: 8),
                              Text('РАНГ', style: sysText(size: 11, color: SysColors.textDim, glow: 0)),
                              Text('${s.rank}-РАНГ', style: sysText(size: 18, bold: true, color: SysColors.cyan, glow: 12)),
                              const SizedBox(height: 8),
                              Text('ТИТУЛ', style: sysText(size: 11, color: SysColors.textDim, glow: 0)),
                              GestureDetector(
                                onTap: () => _pickTitle(context),
                                child: Text(
                                  '${s.titleName}  [изменить]',
                                  style: sysText(size: 14, color: SysColors.blue),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text('УРОВЕНЬ', style: sysText(size: 11, color: SysColors.textDim, glow: 0)),
                            Text(
                              '${s.level}',
                              style: sysText(size: 56, bold: true, color: SysColors.blue, glow: 20),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    BarRow(
                      label: 'HP',
                      valueText: '${s.hp} / ${s.hpMax}',
                      ratio: s.hp / s.hpMax,
                    ),
                    BarRow(
                      label: 'MP',
                      valueText: '${s.mp} / ${s.mpMax}',
                      ratio: s.mp / s.mpMax,
                      color: SysColors.cyan,
                    ),
                    BarRow(
                      label: 'XP',
                      valueText: '${s.xp} / ${s.xpToNext}',
                      ratio: s.xp / s.xpToNext,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppearAnim(
              delay: const Duration(milliseconds: 120),
              child: SystemWindow(
                title: 'ХАРАКТЕРИСТИКИ',
                child: Column(
                  children: [
                    for (final k in statKeys)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 118,
                              child: Text(
                                statNames[k]!.toUpperCase(),
                                style: sysText(size: 12, color: SysColors.textDim, glow: 0),
                              ),
                            ),
                            Expanded(
                              child: NeonBar(value: s.stat(k) / (maxStat + 10), height: 8),
                            ),
                            SizedBox(
                              width: 48,
                              child: Text(
                                '${s.stat(k)}',
                                textAlign: TextAlign.right,
                                style: sysText(size: 20, bold: true, color: SysColors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppearAnim(
              delay: const Duration(milliseconds: 240),
              child: SystemWindow(
                title: 'СЕРИЯ',
                child: Row(
                  children: [
                    Text(
                      '${s.streakShown}',
                      style: sysText(size: 40, bold: true, color: SysColors.blue, glow: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('дней подряд без пропусков', style: sysText(size: 13)),
                          const SizedBox(height: 4),
                          Text(
                            'Рекорд: ${s.bestStreak} · бонус за серию растёт каждый день (до 30)',
                            style: sysText(size: 12, color: SysColors.textDim, glow: 0),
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
}
