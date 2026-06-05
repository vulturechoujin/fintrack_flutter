from datetime import date,timedelta
#This week range
def getThisWeekRange(today:date):
    # Monday of current week
    week_start = today - timedelta(days=today.weekday())
    # Next Monday
    week_end = week_start + timedelta(days=7)
    return {"week_start":week_start,"week_end":week_end}
#Last week range
def getLastWeekRange(today:date):
    # Monday of current week
    week_start = today - 2*timedelta(days=today.weekday())
    week_start = week_start.replace(hour=0, minute=0, second=0, microsecond=0)

    # Next Monday
    week_end = week_start + timedelta(days=7)
    return {"week_start":week_start,"week_end":week_end}
