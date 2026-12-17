import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game_data.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/popups.dart';
import '../widgets/stat_bar.dart';
import '../widgets/system_window.dart';

/// Окно добавления / редактирования своего задания.
Future<void> editCustomQuest(BuildContext context, GameState state, [Quest? q]) async {
  final title = TextEditingController(text: q?.title ?? '');
  final target = TextEditingController(text: '${q?.target ?? 1}');
  final unit = TextEditingController(text: q?.unit ?? '');
  final step = TextEditingController(text: '${q?.step ?? 1}');
  final xp = TextEditingController(text: '${q?.xp ?? 15}');
  String stat = q?.stat ?? 'dis';
  final Quest? existing = q;

  await showSysDialog<void>(
    context,
    title: q == null ? 'НОВОЕ ЗАДАНИЕ' : 'РЕДАКТИРОВАНИЕ',
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Название'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: target,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Цель (число)'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: unit,
                  decoration: const InputDecoration(labelText: 'Единица'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: step,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Шаг кнопки +'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: xp,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Награда XP'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: stat,
            dropdownColor: const Color(0xFF0A1B30),
            decoration: const InputDecoration(labelText: 'Растёт характеристика'),
            items: [
              for (final k in statKeys)
                DropdownMenuItem<String>(value: k, child: Text(statNames[k]!)),
            ],
            onChanged: (v) => setS(() => stat = v ?? stat),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (existing != null) ...[
                SysButton(
                  label: '',
                  icon: Icons.delete_outline,
                  color: SysColors.red,
                  onTap: () {
                    state.deleteCustom(existing.id);
                    Navigator.of(ctx).pop();
                  },
                ),
                const SizedBox(width: 10),
              ],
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
                  label: 'СОХРАНИТЬ',
                  filled: true,
                  onTap: () {
                    final t = title.text.trim();
                    if (t.isEmpty) return;
                    final tg = math.max(1, int.tryParse(target.text.trim()) ?? 1);
                    final st = math.min(tg, math.max(1, int.tryParse(step.text.trim()) ?? 1));
                    final x = math.min(100, math.max(5, int.tryParse(xp.text.trim()) ?? 15));
                    state.saveCustom(Quest(
                      id: q?.id ?? 'c_${DateTime.now().microsecondsSinceEpoch}',
                      title: t,
                      group: 'Свои',
                      stat: stat,
                      target: tg,
                      unit: unit.text.trim(),
                      step: st,
                      xp: x,
                      custom: true,
                    ));
                    Navigator.of(ctx).pop();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class QuestsScreen extends StatelessWidget {
  final GameState state;
  const QuestsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = state;
        final quests = s.questsToday;
        final weekday = parseKey(s.today).weekday;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            AppearAnim(
              child: SystemWindow(
                title: 'ЕЖЕДНЕВНОЕ ЗАДАНИЕ',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${weekdayNames[weekday - 1].toUpperCase()} · ${s.isTrainingToday ? "ДЕНЬ ТРЕНИРОВКИ" : "ДЕНЬ ВОССТАНОВЛЕНИЯ"}',
                      textAlign: TextAlign.center,
                      style: sysText(size: 12, color: SysColors.cyan),
                    ),
                    const SizedBox(height: 10),
                    BarRow(
                      label: 'ВЫПОЛНЕНО',
                      valueText: '${s.doneCount} / ${quests.length}',
                      ratio: s.dayRatio,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'XP за сегодня: ${s.todayXp}',
                        style: sysText(size: 12, color: SysColors.textDim, glow: 0),
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final g in groupOrder)
                      ..._groupBlock(context, g, quests.where((q) => q.group == g).toList()),
                    const SizedBox(height: 14),
                    SysButton(
                      label: 'ДОБАВИТЬ СВОЁ ЗАДАНИЕ',
                      icon: Icons.add,
                      onTap: () => editCustomQuest(context, state),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: SysColors.red.withOpacity(0.8)),
                        color: SysColors.red.withOpacity(0.08),
                        boxShadow: [
                          BoxShadow(color: SysColors.red.withOpacity(0.25), blurRadius: 10),
                        ],
                      ),
                      child: Text(
                        '[!] ВНИМАНИЕ: если задания не будут выполнены до конца дня, '
                        'Система назначит ШТРАФ: потерю опыта и штрафное задание.',
                        textAlign: TextAlign.center,
                        style: sysText(size: 12, color: SysColors.red, height: 1.3),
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

  List<Widget> _groupBlock(BuildContext context, String group, List<Quest> list) {
    if (list.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Text(
          '— ${group.toUpperCase()} —',
          style: sysText(size: 12, color: SysColors.textDim, spacing: 2, glow: 0),
        ),
      ),
      for (final q in list) _QuestRow(state: state, q: q),
    ];
  }
}

class _QuestRow extends StatelessWidget {
  final GameState state;
  final Quest q;
  const _QuestRow({required this.state, required this.q});

  @override
  Widget build(BuildContext context) {
    final isDone = state.done.contains(q.id);
    final prog = state.progressOf(q);
    return GestureDetector(
      onLongPress: q.custom ? () => editCustomQuest(context, state, q) : null,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: BoxDecoration(
          color: isDone ? SysColors.blue.withOpacity(0.08) : Colors.transparent,
          border: Border.all(
            color: (isDone ? SysColors.blueDim : SysColors.blue).withOpacity(0.55),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    q.title,
                    style: sysText(
                      size: 15,
                      color: isDone ? SysColors.textDim : SysColors.text,
                      glow: isDone ? 0 : 6,
                    ).copyWith(
                      decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    counterText(q, prog),
                    style: sysText(size: 13, color: SysColors.cyan, glow: isDone ? 0 : 6),
                  ),
                  Text(
                    '+${q.xp} XP · ${statNames[q.stat]}${q.custom ? " · удерживай для правки" : ""}',
                    style: sysText(size: 10, color: SysColors.textDim, glow: 0),
                  ),
                ],
              ),
            ),
            if (isDone)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.check_circle, color: SysColors.blue, size: 26),
              )
            else ...[
              if (q.target > 1) ...[
                SysButton(
                  label: '',
                  icon: Icons.remove,
                  compact: true,
                  onTap: () => state.bump(q, -1),
                ),
                const SizedBox(width: 5),
                SysButton(
                  label: '',
                  icon: Icons.add,
                  compact: true,
                  onTap: () => state.bump(q, 1),
                ),
                const SizedBox(width: 5),
              ],
              SysButton(
                label: '',
                icon: Icons.check,
                compact: true,
                filled: true,
                onTap: () => state.complete(q),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
