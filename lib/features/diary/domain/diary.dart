import 'package:equatable/equatable.dart';

class DiaryEntry extends Equatable {
  const DiaryEntry({
    required this.id,
    required this.name,
    required this.caffeineMg,
    required this.drunkAt,
  });

  final int id;
  final String name;
  final int caffeineMg;
  final DateTime drunkAt;

  @override
  List<Object?> get props => [id, name, caffeineMg, drunkAt];
}

/// The coffees of the last week, newest first.
class Diary extends Equatable {
  const Diary([this.entries = const []]);

  /// The FDA cites 400 mg a day as an amount not generally associated with
  /// negative effects for most adults.
  /// https://www.fda.gov/consumers/consumer-updates/spilling-beans-how-much-caffeine-too-much
  static const dailyGuidelineMg = 400;
  static const daysKept = 7;

  final List<DiaryEntry> entries;

  List<DiaryEntry> on(DateTime day) => [
    for (final entry in entries)
      if (_isSameDay(entry.drunkAt, day)) entry,
  ];

  int caffeineOn(DateTime day) =>
      on(day).fold(0, (sum, entry) => sum + entry.caffeineMg);

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  List<Object?> get props => [entries];
}
