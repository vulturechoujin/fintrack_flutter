from datetime import date, timedelta
from typing import Any
import database.database_operations as database
import json
from schema.class_schema import Notification,CategorySummary
from decimal import Decimal
import traceback
def over_spending_pattern(app_account_id: str | None = None) -> dict[str, Any] | None:
    try:
        new_notification = None
        today = date.today()
        start_of_this_month = today.replace(day=1)
        end_of_last_month = start_of_this_month - timedelta(days=1)
        list_of_transaction_summary_this_month = database.getTransactionWithCategorizationMonthly(app_account_id,today.month,today.year)
        list_of_transaction_summary_last_month = database.getTransactionWithCategorizationMonthly(app_account_id,end_of_last_month.month,end_of_last_month.year)            
        spending_category_last_month = {}
        spending_category_this_month = {}
        for transaction_summary in list_of_transaction_summary_last_month:
            spending_category_last_month[transaction_summary.get('category')] = transaction_summary.get('total')
        
        
        for transaction_summary in list_of_transaction_summary_last_month:
            spending_category_this_month[transaction_summary.get('category')] = transaction_summary.get('total')
        
        
        for transaction_summary in list_of_transaction_summary_this_month or []:
            current_total = transaction_summary.get('total')
            current_category = transaction_summary.get('category')
            if(current_category == 'Income'):
                pass
            last_total = spending_category_last_month.get(current_category,None)
            if(last_total == None):
                continue
            month_over_month_change = Decimal (current_total/last_total)
            if Decimal(month_over_month_change) > Decimal(1.5):
                today = date.today()
                warning_message = f"You have overspent more than last month on {current_category} about {month_over_month_change} times, from {abs(last_total)} $ to {abs(current_total)} $"
                new_notification = Notification(notificationType = "Spending",notificationTitle = "Overspending expense",notificationMessage = warning_message,notificationCreatedAt=today)
        return new_notification
    except Exception:
        traceback.print_exc()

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
        new_notification = Notification(notificationType = "Spending",notificationTitle= "Weekend Spike",notificationMessage=warning_message,notificationCreatedAt=today)
    return new_notification
def impulse_spending(app_account_id:str) -> dict[str, Any] | None:
    today = date.today()
    start_of_this_month = today.replace(day=1)
    list_of_transactions = database.getTransactionInRange(app_account_id,start_of_this_month.isoformat(),today.isoformat())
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
        new_notification = Notification(notificationType = "Spending",notificationTitle = "Impulse Spending",notificationMessage = warning_message,notificationCreatedAt=today)
    if small_spending_count > 5:
        warning_message = f"You have spent {small_spending_count} transactions under 15$. Beware"
        new_notification = Notification(notificationType="Spending", notificationTitle="Impulse Spending",notificationMessage=warning_message,notificationCreatedAt=today)
    return new_notification
def spending_alert(app_account_id)->list[Notification]:
    list_of_notifications:list[Notification] = []
    notification_1 = over_spending_pattern(app_account_id)
    notification_2 = weekend_spike(app_account_id)
    notification_3 = impulse_spending(app_account_id)
    if(notification_1 is not None):
        list_of_notifications.append(notification_1)
    if(notification_2 is not None):
        list_of_notifications.append(notification_2)
    if(notification_3 is not None):
        list_of_notifications.append(notification_3)
    if(len(list_of_notifications)!=0):
        for new_notification in list_of_notifications:
            database.storeNotificationToDatabase(app_account_id,new_notification)
    return list_of_notifications