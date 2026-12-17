import 'dart:async';

import 'package:flutter/material.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/popups.dart';
import '../widgets/system_window.dart';
import 'penalty_screen.dart';
import 'quests_screen.dart';
import 'raid_screen.dart';
import 'rewards_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'status_screen.dart';

class HomeShell extends StatefulWidget {
  final GameState state;
  const HomeShell({super.key, required this.state});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;
  bool _draining = false;
  Timer? _timer;

  GameState get st => widget.state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    st.addListener(_onState);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      st.rolloverIfNeeded();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _drain());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    st.removeListener(_onState);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      st.rolloverIfNeeded();
    }
  }

  void _onState() {
    Future.microtask(_drain);
  }

  Future<void> _drain() async {
    if (_draining || !mounted) return;
    _draining = true;
    try {
      while (mounted) {
        final e = st.takeNextEvent();
        if (e == null) break;
        await _showEvent(e);
      }
    } finally {
      _draining = false;
    }
  }

  Future<void> _showEvent(GameEvent e) async {
    if (!mounted) return;
    Color color = SysColors.blue;
    bool flash = false;
    bool big = false;
    String button = 'ПРИНЯТЬ';
    switch (e.type) {
      case EventType.penalty:
        color = SysColors.red;
        button = 'ПРИНЯТЬ ШТРАФ';
        break;
      case EventType.levelUp:
        flash = true;
        big = true;
        button = 'ОК';
        break;
      case EventType.allDone:
        button = 'ОТЛИЧНО';
        break;
      default:
        break;
    }
    await showSystemPopup(
      context,
      title: e.title,
      lines: e.lines,
      color: color,
      flash: flash,
      big: big,
      button: button,
      sound: st.soundOn,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget screen;
    switch (_index) {
      case 0:
        screen = StatusScreen(state: st);
        break;
      case 1:
        screen = QuestsScreen(state: st);
        break;
      case 2:
        screen = PenaltyScreen(state: st);
        break;
      case 3:
        screen = RaidScreen(state: st);
        break;
      default:
        screen = MoreScreen(state: st);
    }
    return Scaffold(
      body: SystemBackground(
        child: SafeArea(
          bottom: false,
          child: KeyedSubtree(key: ValueKey(_index), child: screen),
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: st,
        builder: (context, _) => _NavBar(
          index: _index,
          penalty: st.penaltyActive,
          onTap: (i) {
            playSfx(st.soundOn);
            setState(() => _index = i);
          },
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final bool penalty;
  final ValueChanged<int> onTap;
  const _NavBar({required this.index, required this.penalty, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = <_NavDef>[
      const _NavDef(Icons.person_outline, 'СТАТУС'),
      const _NavDef(Icons.checklist, 'ЗАДАНИЯ'),
      const _NavDef(Icons.warning_amber_rounded, 'ШТРАФ'),
      const _NavDef(Icons.shield_outlined, 'РЕЙД'),
      const _NavDef(Icons.menu, 'ЕЩЁ'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xEE050B14),
        border: Border(
          top: BorderSide(color: SysColors.blue.withOpacity(0.7), width: 1),
        ),
        boxShadow: [BoxShadow(color: SysColors.blue.withOpacity(0.25), blurRadius: 14)],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[i].icon,
                          size: 22,
                          color: (i == 2 && penalty)
                              ? SysColors.red
                              : (i == index ? SysColors.blue : SysColors.textDim),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          items[i].label,
                          style: sysText(
                            size: 10,
                            color: (i == 2 && penalty)
                                ? SysColors.red
                                : (i == index ? SysColors.blue : SysColors.textDim),
                            bold: i == index,
                            glow: i == index ? 6 : 0,
                            spacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavDef {
  final IconData icon;
  final String label;
  const _NavDef(this.icon, this.label);
}

/// Вложенная страница с кнопкой «назад».
class SubPage extends StatelessWidget {
  final String title;
  final Widget child;
  const SubPage({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SystemBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    SysButton(
                      label: '',
                      icon: Icons.arrow_back,
                      compact: true,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Text(title, style: sysText(size: 16, bold: true, spacing: 1.5)),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class MoreScreen extends StatelessWidget {
  final GameState state;
  const MoreScreen({super.key, required this.state});

  void _open(BuildContext context, String title, Widget child) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubPage(title: title, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        AppearAnim(
          child: SystemWindow(
            title: 'МЕНЮ',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SysButton(
                  label: 'СТАТИСТИКА',
                  icon: Icons.show_chart,
                  onTap: () => _open(context, 'СТАТИСТИКА', StatsScreen(state: state)),
                ),
                const SizedBox(height: 12),
                SysButton(
                  label: 'НАГРАДЫ',
                  icon: Icons.card_giftcard,
                  onTap: () => _open(context, 'НАГРАДЫ', RewardsScreen(state: state)),
                ),
                const SizedBox(height: 12),
                SysButton(
                  label: 'НАСТРОЙКИ',
                  icon: Icons.settings,
                  onTap: () => _open(context, 'НАСТРОЙКИ', SettingsScreen(state: state)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
