class WorkoutLog {
  final String title;
  final String dayName;
  final String date;
  final int dayIndex;
  final double totalVolume;
  final bool isPersonalRecord;

  WorkoutLog({
    required this.title,
    required this.dayName,
    required this.date,
    required this.dayIndex,
    required this.totalVolume,
    required this.isPersonalRecord,
  });
}
