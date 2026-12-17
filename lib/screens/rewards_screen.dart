import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/popups.dart';
import '../widgets/system_window.dart';

class RewardsScreen extends StatelessWidget {
  final GameState state;
  const RewardsScreen({super.key, required this.state});

  Future<void> _add(BuildContext context) async {
    final title = TextEditingController();
    final lvl = TextEditingController(text: '${state.level + 1}');
    await showSysDialog<void>(
      context,
      title: 'НОВАЯ НАГРАДА',
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Что я получу'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: lvl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'За какой уровень'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SysButton(
                  label: 'ОТМЕНА',
                  color: SysColors.textDim,
                  onTap: () => Navigator.of(ctx).pop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SysButton(
                  label: 'ДОБАВИТЬ',
                  filled: true,
                  onTap: () {
                    final t = title.text.trim();
                    if (t.isEmpty) return;
                    final l = math.max(1, int.tryParse(lvl.text.trim()) ?? 1);
                    state.addReward(t, l);
                    Navigator.of(ctx).pop();
                  },
                ),
              ),
            ],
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
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            AppearAnim(
              child: SystemWindow(
                title: 'НАГРАДЫ',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ставь себе награды за уровни. Получил уровень — заслужил награду.',
                      textAlign: TextAlign.center,
                      style: sysText(size: 12, color: SysColors.textDim, glow: 0, height: 1.3),
                    ),
                    const SizedBox(height: 12),
                    if (s.rewards.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Наград пока нет.',
                          textAlign: TextAlign.center,
                          style: sysText(size: 14, color: SysColors.textDim, glow: 0),
                        ),
                      ),
                    for (final r in s.rewards) _RewardRow(state: s, r: r),
                    const SizedBox(height: 12),
                    SysButton(
                      label: 'ДОБАВИТЬ НАГРАДУ',
                      icon: Icons.add,
                      onTap: () => _add(context),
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

class _RewardRow extends StatelessWidget {
  final GameState state;
  final RewardItem r;
  const _RewardRow({required this.state, required this.r});

  @override
  Widget build(BuildContext context) {
    final unlocked = state.level >= r.level;
    final Color c = r.claimed
        ? SysColors.blueDim
        : (unlocked ? SysColors.cyan : SysColors.textDim);
    Widget trailing;
    if (r.claimed) {
      trailing = Text('ПОЛУЧЕНО', style: sysText(size: 12, color: SysColors.blueDim, glow: 0));
    } else if (unlocked) {
      trailing = SysButton(
        label: 'ПОЛУЧИТЬ',
        compact: true,
        filled: true,
        onTap: () => state.claimReward(r.id),
      );
    } else {
      trailing = Text(
        'НУЖЕН УР. ${r.level}',
        style: sysText(size: 11, color: SysColors.textDim, glow: 0),
      );
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        border: Border.all(color: c.withOpacity(0.6)),
        color: unlocked && !r.claimed ? SysColors.blue.withOpacity(0.08) : Colors.transparent,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.title,
                  style: sysText(size: 15, color: c, glow: unlocked && !r.claimed ? 6 : 0)
                      .copyWith(
                    decoration: r.claimed ? TextDecoration.lineThrough : TextDecoration.none,
                  ),
                ),
                Text(
                  'Уровень ${r.level}',
                  style: sysText(size: 11, color: SysColors.textDim, glow: 0),
                ),
              ],
            ),
          ),
          trailing,
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () async {
              final ok = await sysConfirm(
                context,
                title: 'УДАЛИТЬ НАГРАДУ',
                message: 'Удалить «${r.title}»?',
                yes: 'УДАЛИТЬ',
              );
              if (ok) state.deleteReward(r.id);
            },
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close, size: 18, color: SysColors.textDim),
            ),
          ),
        ],
      ),
    );
  }
}
