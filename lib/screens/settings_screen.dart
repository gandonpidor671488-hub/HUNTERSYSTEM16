import 'package:flutter/material.dart';

import '../game_data.dart';
import '../game_state.dart';
import '../theme.dart';
import '../widgets/popups.dart';
import '../widgets/system_window.dart';

class SettingsScreen extends StatefulWidget {
  final GameState state;
  const SettingsScreen({super.key, required this.state});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name =
      TextEditingController(text: widget.state.name);

  GameState get st => widget.state;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  Future<void> _toggleNotif(bool on) async {
    final ok = await st.setNotif(on, st.notifHour, st.notifMinute);
    if (on && !ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Разрешение на уведомления не выдано.')),
      );
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: st.notifHour, minute: st.notifMinute),
    );
    if (t != null) {
      await st.setNotif(st.notifOn, t.hour, t.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            AppearAnim(
              child: SystemWindow(
                title: 'НАСТРОЙКИ',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Имя Охотника'),
                      onChanged: st.setName,
                    ),
                    const SizedBox(height: 20),
                    Text('ДНИ ТРЕНИРОВОК', style: sysText(size: 12, color: SysColors.textDim, glow: 0)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (int d = 1; d <= 7; d++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: GestureDetector(
                                onTap: () => st.toggleTrainingDay(d),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: st.trainingDays.contains(d)
                                        ? SysColors.blue.withOpacity(0.25)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: st.trainingDays.contains(d)
                                          ? SysColors.blue
                                          : SysColors.blueDim.withOpacity(0.6),
                                    ),
                                  ),
                                  child: Text(
                                    weekdayShort[d - 1],
                                    textAlign: TextAlign.center,
                                    style: sysText(
                                      size: 13,
                                      bold: st.trainingDays.contains(d),
                                      color: st.trainingDays.contains(d)
                                          ? SysColors.blue
                                          : SysColors.textDim,
                                      glow: st.trainingDays.contains(d) ? 6 : 0,
                                      spacing: 0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'В эти дни добавляются тренировочные задания с повышенным XP.',
                      style: sysText(size: 11, color: SysColors.textDim, glow: 0),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text('Напоминания', style: sysText(size: 15)),
                        ),
                        Switch(
                          value: st.notifOn,
                          activeColor: SysColors.blue,
                          onChanged: _toggleNotif,
                        ),
                      ],
                    ),
                    SysButton(
                      label: 'ВРЕМЯ: ${_two(st.notifHour)}:${_two(st.notifMinute)}',
                      icon: Icons.access_time,
                      onTap: _pickTime,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text('Звуки и вибрация', style: sysText(size: 15)),
                        ),
                        Switch(
                          value: st.soundOn,
                          activeColor: SysColors.blue,
                          onChanged: st.setSound,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppearAnim(
              delay: const Duration(milliseconds: 120),
              child: SystemWindow(
                title: 'ОПАСНАЯ ЗОНА',
                color: SysColors.red,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Сброс удалит весь прогресс: уровень, характеристики, историю и награды.',
                      textAlign: TextAlign.center,
                      style: sysText(size: 12, color: SysColors.red, height: 1.3),
                    ),
                    const SizedBox(height: 12),
                    SysButton(
                      label: 'СБРОСИТЬ ПРОГРЕСС',
                      color: SysColors.red,
                      onTap: () async {
                        final ok = await sysConfirm(
                          context,
                          title: 'ПОДТВЕРЖДЕНИЕ',
                          message: 'Точно удалить весь прогресс? Это нельзя отменить.',
                          yes: 'УДАЛИТЬ',
                          color: SysColors.red,
                        );
                        if (ok) {
                          await st.resetAll();
                          _name.text = st.name;
                        }
                      },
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
