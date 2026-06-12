Map<String, DateTime> getWeekRange(DateTime today, int numberOfWeeks) {
  // Monday of current week
  var weekStart = today.subtract(
    Duration(days: today.weekday - DateTime.monday),
  );
  weekStart = weekStart.subtract(
    Duration(days: (numberOfWeeks-1)*7),
  );

  // Next Monday
  final weekEnd = weekStart.add(const Duration(days: 7));

  return {
    'week_start': DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day,
    ),
    'week_end': DateTime(
      weekEnd.year,
      weekEnd.month,
      weekEnd.day,
    ),
  };
}
Map<String, DateTime> getMonthRange(DateTime today) {
  DateTime date = DateTime.now();
  DateTime monthStart = DateTime(date.year,date.month,1);
  DateTime monthEnd = DateTime(date.year,date.month+1,1);
  return{
    'month_start':DateTime(
      monthStart.year,
      monthStart.month,
      monthStart.day,
    ),
    'month_end':DateTime(
      monthEnd.year,
      monthEnd.month,
      monthEnd.year)
  };
}