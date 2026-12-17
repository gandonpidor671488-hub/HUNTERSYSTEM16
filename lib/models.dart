class Quest {
  final String id;
  final String title;
  final String group;
  final String stat;
  final String unit;
  final int target;
  final int step;
  final int xp;
  final bool custom;

  const Quest({
    required this.id,
    required this.title,
    required this.group,
    required this.stat,
    required this.target,
    required this.unit,
    required this.xp,
    this.step = 1,
    this.custom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'stat': stat,
        'unit': unit,
        'target': target,
        'step': step,
        'xp': xp,
      };

  factory Quest.fromJson(Map<String, dynamic> j) => Quest(
        id: j['id'] as String,
        title: j['title'] as String,
        group: 'Свои',
        stat: (j['stat'] as String?) ?? 'dis',
        unit: (j['unit'] as String?) ?? '',
        target: (j['target'] as num?)?.toInt() ?? 1,
        step: (j['step'] as num?)?.toInt() ?? 1,
        xp: (j['xp'] as num?)?.toInt() ?? 10,
        custom: true,
      );
}

String counterText(Quest q, int progress) {
  final u = q.unit.isEmpty ? '' : ' ${q.unit}';
  return '[$progress/${q.target}$u]';
}

class RewardItem {
  final String id;
  String title;
  int level;
  bool claimed;

  RewardItem({
    required this.id,
    required this.title,
    required this.level,
    this.claimed = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'level': level,
        'claimed': claimed,
      };

  factory RewardItem.fromJson(Map<String, dynamic> j) => RewardItem(
        id: j['id'] as String,
        title: j['title'] as String,
        level: (j['level'] as num?)?.toInt() ?? 1,
        claimed: (j['claimed'] as bool?) ?? false,
      );
}

class PenaltyDef {
  final String title;
  final String unit;
  final int target;
  final int step;
  const PenaltyDef(this.title, this.target, this.unit, this.step);
}

class TitleDef {
  final String id;
  final String name;
  final String desc;
  const TitleDef(this.id, this.name, this.desc);
}

// Порядок важен: окна показываются в этом порядке.
enum EventType { penalty, newQuest, penaltyCleared, allDone, raid, title, levelUp }

class GameEvent {
  static int _counter = 0;
  final int seq = _counter++;
  final EventType type;
  final String title;
  final List<String> lines;
  GameEvent(this.type, this.title, [this.lines = const []]);
}

// ---------- Даты ----------

String dateKey(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-$m-$day';
}

DateTime parseKey(String k) {
  final p = k.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

String shiftKey(String key, int days) {
  final d = parseKey(key);
  return dateKey(DateTime(d.year, d.month, d.day + days));
}

int daysBetween(String a, String b) {
  final da = parseKey(a);
  final db = parseKey(b);
  return DateTime.utc(db.year, db.month, db.day)
      .difference(DateTime.utc(da.year, da.month, da.day))
      .inDays;
}

String weekStartKey(DateTime d) {
  final m = DateTime(d.year, d.month, d.day - (d.weekday - 1));
  return dateKey(m);
}

String shortDate(String key) => '${key.substring(8)}.${key.substring(5, 7)}';
