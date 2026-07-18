from datetime import date, timedelta
from typing import Any
import database.database_operations as database
import json
from schema.class_schema import Notification
def over_spending_pattern(app_account_id: str | None = None) -> dict[str, Any] | None:
    new_notification = None
    today = date.today()
    list_of_transaction_summary = database.getTransactionWithCategorizationMonthly(app_account_id,today.month,today.year)
    for item in list_of_transaction_summary or []:
        month_over_month_change = getattr(item, "monthOverMonthChange", None)
        start_of_this_month = today.replace(day=1)
        end_of_this_month = today
        start_of_last_month = (start_of_this_month - timedelta(days=1)).replace(day=1)
        end_of_last_month = start_of_this_month - timedelta(days=1)

        if month_over_month_change is None:
            continue
        if float(month_over_month_change) > 0.3:
            today = date.today()
            start_of_this_month = today.replace(day=1)
            end_of_this_month = today
            start_of_last_month = (start_of_this_month - timedelta(days=1)).replace(day=1)
            end_of_last_month = start_of_this_month - timedelta(days=1)
            warning_message = f"You have overspent more than last month on {getattr(item, 'category', None)} about {month_over_month_change}"
            last_month_total = database.getTotalTransferAmountInRange(
                app_account_id,
                start_of_last_month.isoformat(),
                end_of_last_month.isoformat(),
            )
            this_month_total = database.getTotalTransferAmountInRange(
                app_account_id,
                start_of_this_month.isoformat(),
                end_of_this_month.isoformat(),
            )
            new_notification = Notification("","","overspending","Overspending expense",getattr(item, "category", None),warning_message)
    return new_notification


def weekend_spike(app_account_id: str | None = None, current_date: date | None = None) -> dict[str, Any] | None:
    new_notification = None
    today = current_date or date.today()
    if today.weekday() not in {5, 6}:
        return None
    weekday_start = today - timedelta(days=today.weekday())
    weekday_end = today
    weekend_start = today - timedelta(days=today.weekday() - 5)
    weekend_end = today

    weekday_total = database.getTotalTransferAmountInRange(app_account_id, weekday_start.isoformat(), weekday_end.isoformat())
    weekend_total = database.getTotalTransferAmountInRange(app_account_id, weekend_start.isoformat(), weekend_end.isoformat())

    if weekday_total == 0:
        return None

    ratio = weekend_total / weekday_total
    if ratio > 0.65:
        warning_message = f"You spent at {ratio*100} percent in weekend compared to the weekday figure."
        new_notification = Notification("","","weekend_spike","Weekend Spending",warning_message)
    return new_notification
def impulse_spending(app_account_id:str) -> dict[str, Any] | None:
    today = date.today()
    start_of_this_month = today.replace(day=1)
    list_of_transactions = database.getTransactionInRange(app_account_id,start_of_this_month,today)
    small_spending_count = 0
    new_notification = None
    for item in list_of_transactions or []:
        amount = getattr(item, "transferAmount", None)
        if amount is None:
            continue
        try:
            numeric_amount = float(amount)
        except (TypeError, ValueError):
            continue
        if numeric_amount < 15:
            small_spending_count += 1
    if small_spending_count > 8:
        warning_message = f"You have spent {small_spending_count} transactions under 15$. Beware"
        new_notification = Notification("","","high_impulse_spending",warning_message)
    if small_spending_count > 5:
        warning_message = f"You have spent {small_spending_count} transactions under 15$. Beware"
        new_notification = Notification("","","low_impulse_spending",warning_message)
    return new_notification
def spending_alert(app_account_id):
    list_of_notifications = []
    notification_1 = over_spending_pattern(app_account_id)
    notification_2 = weekend_spike(app_account_id)
    notification_3 = impulse_spending(app_account_id)
    if(notification_1 is not None):
        list_of_notifications.append(notification_1)
    if(notification_2 is not None):
        list_of_notifications.append(notification_2)
    if(notification_3 is not None):
        list_of_notifications.append(notification_3)
    return spending_alert