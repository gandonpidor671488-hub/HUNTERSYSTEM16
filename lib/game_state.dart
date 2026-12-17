import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game_data.dart';
import 'models.dart';
import 'notifications.dart';
import 'theme.dart';

class GameState extends ChangeNotifier {
  static const String _saveKey = 'solo_system_save_v1';

  // ---- профиль ----
  String name = 'Охотник';
  int level = 1;
  int xp = 0;
  Map<String, int> stats = {'str': 10, 'end': 10, 'int': 10, 'dis': 10, 'hea': 10};
  List<String> titles = ['newbie'];
  String activeTitle = 'newbie';

  // ---- настройки ----
  bool soundOn = true;
  bool notifOn = false;
  int notifHour = 8;
  int notifMinute = 0;
  List<int> trainingDays = [1, 3, 5];
  List<Quest> customQuests = [];

  // ---- сегодняшний день ----
  String today = '';
  Map<String, int> progress = {};
  Set<String> done = <String>{};
  bool fullDone = false;

  // ---- штрафная зона ----
  bool penaltyActive = false;
  String penaltyTitle = '';
  String penaltyUnit = '';
  int penaltyTarget = 0;
  int penaltyStep = 1;
  int penaltyProgress = 0;

  // ---- серия ----
  int streak = 0;
  int bestStreak = 0;
  String lastFullDate = '';

  // ---- рейд ----
  String weekKey = '';
  int weekTrain = 0;
  int weekRead = 0;
  int weekFull = 0;
  bool raidClaimed = false;
  int raidsWon = 0;
  static const int raidReadTarget = 5;
  static const int raidFullTarget = 4;
  static const int raidRewardXp = 300;

  // ---- история ----
  Map<String, int> xpHistory = {};
  List<Map<String, dynamic>> log = [];
  List<RewardItem> rewards = [];
  int totalDone = 0;

  // ---- очередь окон ----
  final List<GameEvent> events = [];
  bool loaded = false;

  // =====================================================================
  //  Загрузка и сохранение
  // =====================================================================

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_saveKey);
    if (raw != null) {
      try {
        _fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
      } catch (_) {
        _fromJson(<String, dynamic>{});
      }
    } else {
      _fromJson(<String, dynamic>{});
      rewards = _defaultRewards();
    }
    rolloverIfNeeded();
    if (!events.any((e) => e.type == EventType.newQuest)) {
      events.add(_newQuestEvent());
    }
    loaded = true;
    await _save();
    Notifier.apply(notifOn, notifHour, notifMinute);
  }

  List<RewardItem> _defaultRewards() => [
        RewardItem(id: 'r_start1', title: 'Посмотреть фильм', level: 3),
        RewardItem(id: 'r_start2', title: 'Купить что-то приятное', level: 10),
      ];

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_saveKey, jsonEncode(_toJson()));
    } catch (_) {}
  }

  Map<String, dynamic> _toJson() => {
        'name': name,
        'level': level,
        'xp': xp,
        'stats': stats,
        'titles': titles,
        'activeTitle': activeTitle,
        'soundOn': soundOn,
        'notifOn': notifOn,
        'notifHour': notifHour,
        'notifMinute': notifMinute,
        'trainingDays': trainingDays,
        'custom': customQuests.map((q) => q.toJson()).toList(),
        'today': today,
        'progress': progress,
        'done': done.toList(),
        'fullDone': fullDone,
        'penalty': {
          'active': penaltyActive,
          'title': penaltyTitle,
          'unit': penaltyUnit,
          'target': penaltyTarget,
          'step': penaltyStep,
          'progress': penaltyProgress,
        },
        'streak': streak,
        'bestStreak': bestStreak,
        'lastFull': lastFullDate,
        'week': {
          'key': weekKey,
          'train': weekTrain,
          'read': weekRead,
          'full': weekFull,
          'claimed': raidClaimed,
          'won': raidsWon,
        },
        'history': xpHistory,
        'log': log,
        'rewards': rewards.map((r) => r.toJson()).toList(),
        'totalDone': totalDone,
      };

  Map<String, int> _intMap(dynamic m) {
    final out = <String, int>{};
    if (m is Map) {
      m.forEach((k, v) {
        out[k.toString()] = (v as num).toInt();
      });
    }
    return out;
  }

  int _int(dynamic v, int def) => (v as num?)?.toInt() ?? def;

  void _fromJson(Map<String, dynamic> j) {
    name = (j['name'] as String?) ?? 'Охотник';
    level = _int(j['level'], 1);
    xp = _int(j['xp'], 0);
    final st = (j['stats'] as Map?) ?? {};
    stats = {for (final k in statKeys) k: _int(st[k], 10)};
    titles = ((j['titles'] as List?)?.cast<String>().toList()) ?? ['newbie'];
    activeTitle = (j['activeTitle'] as String?) ?? 'newbie';
    soundOn = (j['soundOn'] as bool?) ?? true;
    notifOn = (j['notifOn'] as bool?) ?? false;
    notifHour = _int(j['notifHour'], 8);
    notifMinute = _int(j['notifMinute'], 0);
    trainingDays = ((j['trainingDays'] as List?)
            ?.map((e) => (e as num).toInt())
            .toList()) ??
        [1, 3, 5];
    customQuests = ((j['custom'] as List?) ?? [])
        .map((e) => Quest.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    today = (j['today'] as String?) ?? '';
    progress = _intMap(j['progress']);
    done = ((j['done'] as List?)?.cast<String>().toSet()) ?? <String>{};
    fullDone = (j['fullDone'] as bool?) ?? false;
    final p = (j['penalty'] as Map?) ?? {};
    penaltyActive = (p['active'] as bool?) ?? false;
    penaltyTitle = (p['title'] as String?) ?? '';
    penaltyUnit = (p['unit'] as String?) ?? '';
    penaltyTarget = _int(p['target'], 0);
    penaltyStep = _int(p['step'], 1);
    penaltyProgress = _int(p['progress'], 0);
    streak = _int(j['streak'], 0);
    bestStreak = _int(j['bestStreak'], 0);
    lastFullDate = (j['lastFull'] as String?) ?? '';
    final w = (j['week'] as Map?) ?? {};
    weekKey = (w['key'] as String?) ?? '';
    weekTrain = _int(w['train'], 0);
    weekRead = _int(w['read'], 0);
    weekFull = _int(w['full'], 0);
    raidClaimed = (w['claimed'] as bool?) ?? false;
    raidsWon = _int(w['won'], 0);
    xpHistory = _intMap(j['history']);
    log = ((j['log'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    rewards = ((j['rewards'] as List?) ?? [])
        .map((e) => RewardItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    totalDone = _int(j['totalDone'], 0);
  }

  // =====================================================================
  //  Задания дня
  // =====================================================================

  List<Quest> questsFor(DateTime date) {
    final list = <Quest>[...baseQuests];
    list.addAll(trainingDays.contains(date.weekday) ? trainingQuests : restQuests);
    list.addAll(customQuests);
    return list;
  }

  List<Quest> get questsToday => questsFor(parseKey(today));

  bool get isTrainingToday => trainingDays.contains(parseKey(today).weekday);

  int progressOf(Quest q) => done.contains(q.id) ? q.target : (progress[q.id] ?? 0);

  int get doneCount => questsToday.where((q) => done.contains(q.id)).length;

  double get dayRatio {
    final total = questsToday.length;
    return total == 0 ? 0.0 : doneCount / total;
  }

  int get todayXp => xpHistory[today] ?? 0;

  // =====================================================================
  //  Смена дня
  // =====================================================================

  /// Возвращает true, если наступил новый день.
  bool rolloverIfNeeded() {
    final now = DateTime.now();
    final key = dateKey(now);
    if (today == key) return false;

    if (today.isNotEmpty) {
      final prev = parseKey(today);
      final gap = daysBetween(today, key);
      final missed = questsFor(prev).where((q) => !done.contains(q.id)).toList();
      int loss = 0;
      if (missed.isNotEmpty) {
        loss += missed.fold<int>(0, (a, q) => a + q.xp) ~/ 2;
      }
      if (gap > 1) loss += (gap - 1) * 40;
      if (penaltyActive) loss += 30;
      if (loss > 0) {
        loss = math.min(loss, 300);
        final real = math.min(loss, xp);
        xp -= real;
        streak = 0;
        _startPenalty(key, real);
      }
    }

    today = key;
    progress = {};
    done = <String>{};
    fullDone = false;

    final wk = weekStartKey(now);
    if (weekKey != wk) {
      weekKey = wk;
      weekTrain = 0;
      weekRead = 0;
      weekFull = 0;
      raidClaimed = false;
    }

    events.add(_newQuestEvent());
    _save();
    notifyListeners();
    return true;
  }

  GameEvent _newQuestEvent() {
    return GameEvent(EventType.newQuest, 'УВЕДОМЛЕНИЕ', [
      'Игрок, ты получил новое задание.',
      isTrainingToday
          ? 'Сегодня день тренировки. Награда повышена.'
          : 'Сегодня день лёгкой активности и восстановления.',
      'Выполни все задания до конца дня.',
    ]);
  }

  void _startPenalty(String key, int lost) {
    final def = penaltyPool[parseKey(key).day % penaltyPool.length];
    penaltyActive = true;
    penaltyTitle = def.title;
    penaltyUnit = def.unit;
    penaltyTarget = def.target;
    penaltyStep = def.step;
    penaltyProgress = 0;
    events.add(GameEvent(EventType.penalty, 'ШТРАФНАЯ ЗОНА', [
      'Ты не выполнил задания в срок.',
      'Потеряно опыта: $lost XP',
      'Штрафное задание: ${def.title} [${def.target} ${def.unit}]',
      'Серия дней сброшена.',
    ]));
  }

  GameEvent? takeNextEvent() {
    if (events.isEmpty) return null;
    events.sort((a, b) {
      final c = a.type.index.compareTo(b.type.index);
      return c != 0 ? c : a.seq.compareTo(b.seq);
    });
    return events.removeAt(0);
  }

  // =====================================================================
  //  Выполнение заданий
  // =====================================================================

  void bump(Quest q, int dir) {
    if (done.contains(q.id)) return;
    final cur = progress[q.id] ?? 0;
    final next = math.min(q.target, math.max(0, cur + dir * q.step));
    if (next == cur) return;
    progress[q.id] = next;
    if (next >= q.target) {
      _finish(q);
    } else {
      playSfx(soundOn);
      _save();
      notifyListeners();
    }
  }

  void complete(Quest q) {
    if (done.contains(q.id)) return;
    progress[q.id] = q.target;
    _finish(q);
  }

  void _finish(Quest q) {
    playSfx(soundOn, strong: true);
    done.add(q.id);
    totalDone++;
    final gain = q.xp >= 30 ? 2 : 1;
    stats[q.stat] = (stats[q.stat] ?? 0) + gain;
    if (q.id == 'train_main') weekTrain++;
    if (q.id == 'mind_read') weekRead++;
    _addXp(q.xp, q.title);
    _checkFull();
    _checkRaid();
    _checkTitles();
    _save();
    notifyListeners();
  }

  void _addXp(int amount, String why) {
    if (amount <= 0) return;
    xp += amount;
    xpHistory[today] = (xpHistory[today] ?? 0) + amount;
    log.insert(0, {'d': today, 't': why, 'xp': amount});
    if (log.length > 200) log.removeRange(200, log.length);

    final oldRank = rankFor(level);
    final oldLevel = level;
    while (xp >= xpForLevel(level)) {
      xp -= xpForLevel(level);
      level++;
    }
    if (level > oldLevel) {
      final lines = <String>['Уровень повышен: $oldLevel > $level'];
      final newRank = rankFor(level);
      if (newRank != oldRank) lines.add('НОВЫЙ РАНГ: $newRank');
      for (final r in rewards) {
        if (!r.claimed && r.level > oldLevel && r.level <= level) {
          lines.add('Награда доступна: ${r.title}');
        }
      }
      events.add(GameEvent(EventType.levelUp, 'LEVEL UP', lines));
    }
  }

  void _checkFull() {
    if (fullDone) return;
    if (!questsToday.every((q) => done.contains(q.id))) return;
    fullDone = true;
    streak = (lastFullDate == shiftKey(today, -1)) ? streak + 1 : 1;
    lastFullDate = today;
    if (streak > bestStreak) bestStreak = streak;
    weekFull++;
    final bonus = math.min(streak, 30) * 5;
    _addXp(50, 'Все задания дня выполнены');
    _addXp(bonus, 'Бонус серии ($streak дн.)');
    events.add(GameEvent(EventType.allDone, 'ЗАДАНИЕ ВЫПОЛНЕНО', [
      'Все задания дня завершены.',
      'Награда: +50 XP',
      'Серия: $streak дн. Бонус: +$bonus XP',
    ]));
  }

  // =====================================================================
  //  Рейд
  // =====================================================================

  int get raidTrainTarget => trainingDays.length;

  bool get raidComplete =>
      weekTrain >= raidTrainTarget &&
      weekRead >= raidReadTarget &&
      weekFull >= raidFullTarget;

  int get raidDaysLeft => 7 - DateTime.now().weekday;

  void _checkRaid() {
    if (raidClaimed || !raidComplete) return;
    raidClaimed = true;
    raidsWon++;
    for (final k in statKeys) {
      stats[k] = (stats[k] ?? 0) + 1;
    }
    _addXp(raidRewardXp, 'Рейд завершён');
    events.add(GameEvent(EventType.raid, 'РЕЙД ЗАВЕРШЁН', [
      'Недельная цель достигнута.',
      'Награда: +$raidRewardXp XP',
      'Все характеристики +1',
    ]));
  }

  // =====================================================================
  //  Титулы
  // =====================================================================

  void _grant(String id) {
    if (titles.contains(id)) return;
    titles.add(id);
    activeTitle = id;
    final t = titleById(id);
    events.add(GameEvent(EventType.title, 'НОВЫЙ ТИТУЛ', [t.name, t.desc]));
  }

  void _checkTitles() {
    if (bestStreak >= 3) _grant('streak3');
    if (bestStreak >= 7) _grant('streak7');
    if (bestStreak >= 14) _grant('streak14');
    if (bestStreak >= 30) _grant('streak30');
    if (raidsWon >= 1) _grant('raid1');
    if (totalDone >= 100) _grant('tasks100');
    if (level >= 10) _grant('lvl10');
    if (level >= 20) _grant('lvl20');
  }

  void setActiveTitle(String id) {
    if (!titles.contains(id)) return;
    activeTitle = id;
    _save();
    notifyListeners();
  }

  // =====================================================================
  //  Штраф
  // =====================================================================

  void penaltyBump(int dir) {
    if (!penaltyActive) return;
    final next = math.min(penaltyTarget, math.max(0, penaltyProgress + dir * penaltyStep));
    if (next == penaltyProgress) return;
    penaltyProgress = next;
    if (next >= penaltyTarget) {
      _clearPenalty();
    } else {
      playSfx(soundOn);
      _save();
      notifyListeners();
    }
  }

  void penaltyComplete() {
    if (!penaltyActive) return;
    penaltyProgress = penaltyTarget;
    _clearPenalty();
  }

  void _clearPenalty() {
    playSfx(soundOn, strong: true);
    penaltyActive = false;
    events.add(GameEvent(EventType.penaltyCleared, 'ШТРАФ ПОГАШЕН', [
      'Штрафное задание выполнено.',
      'Состояние восстановлено.',
    ]));
    _save();
    notifyListeners();
  }

  // =====================================================================
  //  Параметры игрока
  // =====================================================================

  int stat(String k) => stats[k] ?? 0;

  int get xpToNext => xpForLevel(level);
  String get rank => rankFor(level);
  String get titleName => titleById(activeTitle).name;

  int get hpMax => 100 + stat('hea') * 5 + level * 10;
  int get hp => penaltyActive ? (hpMax * 0.6).round() : hpMax;
  int get mpMax => 50 + stat('int') * 3 + level * 5;
  int get mp => (mpMax * (0.4 + 0.6 * dayRatio)).round();

  int get streakShown {
    if (lastFullDate.isEmpty || today.isEmpty) return 0;
    return daysBetween(lastFullDate, today) <= 1 ? streak : 0;
  }

  List<int> lastDaysXp(int n) {
    return [for (int i = n - 1; i >= 0; i--) xpHistory[shiftKey(today, -i)] ?? 0];
  }

  List<String> lastDaysLabels(int n) {
    return [for (int i = n - 1; i >= 0; i--) '${parseKey(shiftKey(today, -i)).day}'];
  }

  // =====================================================================
  //  Свои задания
  // =====================================================================

  void saveCustom(Quest q) {
    final i = customQuests.indexWhere((e) => e.id == q.id);
    if (i >= 0) {
      customQuests[i] = q;
    } else {
      customQuests.add(q);
    }
    _save();
    notifyListeners();
  }

  void deleteCustom(String id) {
    customQuests.removeWhere((e) => e.id == id);
    progress.remove(id);
    _save();
    notifyListeners();
  }

  // =====================================================================
  //  Награды
  // =====================================================================

  void addReward(String title, int lvl) {
    rewards.add(RewardItem(
      id: 'r_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      level: lvl,
    ));
    rewards.sort((a, b) => a.level.compareTo(b.level));
    _save();
    notifyListeners();
  }

  void deleteReward(String id) {
    rewards.removeWhere((r) => r.id == id);
    _save();
    notifyListeners();
  }

  void claimReward(String id) {
    for (final r in rewards) {
      if (r.id == id && level >= r.level) {
        r.claimed = true;
      }
    }
    playSfx(soundOn, strong: true);
    _save();
    notifyListeners();
  }

  // =====================================================================
  //  Настройки
  // =====================================================================

  void setName(String v) {
    final t = v.trim();
    name = t.isEmpty ? 'Охотник' : t;
    _save();
    notifyListeners();
  }

  void setSound(bool v) {
    soundOn = v;
    _save();
    notifyListeners();
  }

  void toggleTrainingDay(int weekday) {
    if (trainingDays.contains(weekday)) {
      trainingDays.remove(weekday);
    } else {
      trainingDays.add(weekday);
      trainingDays.sort();
    }
    _save();
    notifyListeners();
  }

  /// Возвращает false, если разрешение на уведомления не дали.
  Future<bool> setNotif(bool on, int h, int m) async {
    bool ok = true;
    if (on) ok = await Notifier.requestPermission();
    notifOn = on && ok;
    notifHour = h;
    notifMinute = m;
    await Notifier.apply(notifOn, h, m);
    await _save();
    notifyListeners();
    return ok;
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saveKey);
    _fromJson(<String, dynamic>{});
    rewards = _defaultRewards();
    events.clear();
    rolloverIfNeeded();
    await Notifier.apply(false, notifHour, notifMinute);
    await _save();
    notifyListeners();
  }
}
