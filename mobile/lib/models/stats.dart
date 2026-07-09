class SleepGoal {
  final int minMinutes;
  final int maxMinutes;
  final int targetMinutes;
  final String label;

  SleepGoal({
    required this.minMinutes,
    required this.maxMinutes,
    required this.targetMinutes,
    required this.label,
  });

  factory SleepGoal.fromJson(Map<String, dynamic> json) => SleepGoal(
        minMinutes: json['minMinutes'] as int,
        maxMinutes: json['maxMinutes'] as int,
        targetMinutes: json['targetMinutes'] as int,
        label: json['label'] as String,
      );

  String get rangeLabel {
    final min = (minMinutes / 60).round();
    final max = (maxMinutes / 60).round();
    return '$min–$max soat';
  }
}

/// Bugungi to'liq statistika (suv va kaloriya AI orqali avtomatik)
class TodayStats {
  final String date;
  final int steps;
  final double km;
  final int calories; // AI hisoblagan kunlik kaloriya
  final int waterRecommendedMl; // AI tavsiya etgan kunlik suv
  final String aiNote;
  final bool aiPowered;
  final int? sleepMinutes;
  final SleepGoal sleepGoal;

  TodayStats({
    required this.date,
    required this.steps,
    required this.km,
    required this.calories,
    required this.waterRecommendedMl,
    required this.aiNote,
    required this.aiPowered,
    required this.sleepMinutes,
    required this.sleepGoal,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) => TodayStats(
        date: json['date'] as String,
        steps: json['steps'] as int,
        km: (json['km'] as num).toDouble(),
        calories: json['calories'] as int,
        waterRecommendedMl: json['waterRecommendedMl'] as int,
        aiNote: json['aiNote'] as String? ?? '',
        aiPowered: json['aiPowered'] as bool? ?? false,
        sleepMinutes: json['sleepMinutes'] as int?,
        sleepGoal:
            SleepGoal.fromJson(json['sleepGoal'] as Map<String, dynamic>),
      );

  String get sleepHoursLabel {
    if (sleepMinutes == null) return '—';
    final h = sleepMinutes! ~/ 60;
    final m = sleepMinutes! % 60;
    return '$h.${m.toString().padLeft(2, '0')}';
  }
}

/// Grafik uchun bir kunlik nuqta
class DayStat {
  final String date;
  final String label;
  final int steps;
  final double km;
  final bool isToday;

  DayStat({
    required this.date,
    required this.label,
    required this.steps,
    required this.km,
    required this.isToday,
  });

  factory DayStat.fromJson(Map<String, dynamic> json) => DayStat(
        date: json['date'] as String,
        label: json['label'] as String,
        steps: json['steps'] as int,
        km: (json['km'] as num).toDouble(),
        isToday: json['isToday'] as bool,
      );
}
