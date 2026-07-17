from datetime import date, timedelta
from typing import Any
from database.database_operations import database

def over_spending_pattern(list_of_transaction_summary: list[Any], app_account_id: str | None = None) -> dict[str, Any] | None:
    for item in list_of_transaction_summary or []:
        month_over_month_change = getattr(item, "monthOverMonthChange", None)
        if month_over_month_change is None:
            continue

        if float(month_over_month_change) > 0.3:
            today = date.today()
            start_of_this_month = today.replace(day=1)
            end_of_this_month = today
            start_of_last_month = (start_of_this_month - timedelta(days=1)).replace(day=1)
            end_of_last_month = start_of_this_month - timedelta(days=1)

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

            return {
                "type": "overspending",
                "category": getattr(item, "category", None),
                "increase": float(month_over_month_change),
                "last_month": last_month_total,
                "this_month": this_month_total,
            }
    return None


def weekend_spike(app_account_id: str | None = None, current_date: date | None = None) -> dict[str, Any] | None:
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
        return {
            "type": "weekend_spike",
            "ratio": round(ratio, 2),
        }
    return None


def impulse_spending(list_of_transactions: list[Any]) -> dict[str, Any] | None:
    small_spending_count = 0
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
        return {"type": "high_impulse_spending", "number": small_spending_count}
    if small_spending_count > 5:
        return {"type": "mild_impulse_spending", "number": small_spending_count}
    return None
