import 'package:date_kit/date_kit.dart';

Map<String, DateTime> getDayRange(DateTime today) {
  // Monday of current week
  var dayStart = DateTime(today.year,today.month,today.day,0,0,0,0,0);
  return{
    'day_start':dayStart,
    'day_end':today,
  };
}

Map<String, DateTime> getWeekRange(DateTime today, int numberOfWeeks) {
  // Monday of current week 
  var weekStart = today.subtract(
    Duration(days: today.weekday - DateTime.monday),
  );
  weekStart = weekStart.subtract(
    Duration(days: (numberOfWeeks-1)*7),
  );

  var weekEnd = today;
  // weekStart = weekStart.add(Duration(hours: 8));
  // weekEnd = weekEnd.add(Duration(hours: 8));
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
  DateTime monthStart = DateTime(today.year,today.month,1);
  DateTime monthEnd  = DateTime(today.year,today.month+1,1);
  monthEnd = monthEnd.subtract(const Duration(days: 1));
  return{
    'month_start':DateTime(
      monthStart.year,
      monthStart.month,
      monthStart.day,
    ),
    'month_end':DateTime(
      monthEnd.year,
      monthEnd.month,
      monthEnd.day)
  };
}

// Map<String, DateTime> getYearRange(DateTime today) {
//   DateTime yearStart = DateTime(today.year,1,1);
//   DateTime yearEnd = DateTime(month+1,today.day);
//   return{today.year,today.
//     'year_start':DateTime(
//       yearStart.year,
//       yearStart.month,
//       yearStart.day,
//     ),
//     'year_end':DateTime(
//       yearEnd.year,
//       yearEnd.month,
//       yearEnd.day)
//   };
// }

Map<String, DateTime> getTwelveMonth(DateTime today) {
  DateTime yearEnd = DateTime(today.year,today.month,today.day);
  DateTime yearStart = today;
  yearStart = addMonths(yearStart,-12);
  return{
    'year_start':DateTime(
      yearStart.year,
      yearStart.month,
      yearStart.day,
    ),
    'year_end':DateTime(
      yearEnd.year,
      yearEnd.month,
      yearEnd.day)
  };
}
