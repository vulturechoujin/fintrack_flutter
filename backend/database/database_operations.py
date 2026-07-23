import os
from database.database import supabase
from datetime import date
import schema.class_schema as schema
from datetime import datetime
import traceback
# Get account balance from BankAccount table
def getAccountBalanceFromDatabase(appAccountId):
    response = (supabase.table("BankAccount")
                .select("balance")
                .eq("appAccountId", appAccountId)
                .execute())
    total_balance = sum(float(item.get("balance", 0) or 0) for item in (response.data or []))
    return total_balance
# Update account balance in BankAccount table
def updateAccountBalanceInDatabase(appAccountId, balance):
    response = (supabase.table("BankAccount")
                .update({"balance": balance })
                .eq("appAccountId", appAccountId)
                .execute())
    return response

# Get all transactions for a bank account
def getTransactionInDatabase(appAccountId):
    response = (supabase.table("Transaction")
                .select("*")
                .eq("appAccountId", appAccountId)
                .order('transferDate', desc=True)
                .execute())
    return response.data

# Get transactions within a date range for a bank account
def getTransactionInRange(appAccountId, start_date: str, end_date: str,limit:int = 0,offset:int=0):
    if(start_date == "" and end_date == ""):
        response = (supabase.table("Transaction")
                    .select("*")
                    .eq("appAccountId", appAccountId)
                    .order('transferDate',desc=True)
                    .range(offset, offset + limit - 1)
                    .execute())
    else:
        response = (supabase.table("Transaction")
            .select("*")
            .eq("appAccountId", appAccountId)
            .gte("transferDate",start_date)
            .lte("transferDate", end_date)
            .order('transferDate',desc=True)
            .execute())
    return response.data
#Update transaction from database
def updateTransactionInDatabase(new_transaction):
    try:
        transaction_id = new_transaction['transactionId']
        old_response = (supabase.table("Transaction")
                        .select("transferAmount")
                        .eq("transactionId", transaction_id)
                        .execute())
        old_data = old_response.data or []
        if not old_data:
            return None

        old_amount = float(old_data[0].get('transferAmount') or 0)
        bank_account_id = getBankAccountIdFromDatabase(new_transaction['appAccountId'])

        response = (supabase.table("Transaction")
            .update({
                "transferAmount": new_transaction['transferAmount'],
                "category": new_transaction['category'],
                "merchantDescription": new_transaction['merchantDescription'],
            })
            .eq("transactionId", transaction_id)
            .execute()
        )

        new_amount = float(new_transaction['transferAmount'] or 0)
        balance_change = new_amount - old_amount
        if balance_change != 0:
            supabase.rpc(
                "update_balance",
                {
                    "bank_account_id": bank_account_id,
                    "p_change": balance_change,
                }
            ).execute()

        return response.data
    except Exception as exc:
        traceback.print_exc()
        return None
# Get transaction totals grouped by type
def getTransactionInGroupFromDatabase(appAccountId):
    # Query the transaction_totals_by_type view and filter by appAccountId
    response = (supabase.table("transaction_totals_by_type")
                .select("*")
                .execute())
    return response.data

# Get transfer amounts for a bank account
def getTransferAmount(appAccountId):
    response = (supabase.table("Transaction")
                .select("transferAmount", "transferDate")
                .eq("appAccountId", appAccountId)
                .execute())
    return response.data

# Store a new transaction in the database
def storeTransactionToDatabase(newTransaction:schema.Transaction):
    response = (supabase.table("Transaction")
                .upsert({
                    "bankAccountId": newTransaction.bankAccountId,
                    "appAccountId":newTransaction.appAccountId,
                    "transferAmount": newTransaction.transferAmount,
                    "transferDate": newTransaction.transferDate.isoformat(),
                    "merchantDescription": newTransaction.merchantDescription,
                    "category": newTransaction.category,
                })
                .execute())
    supabase.rpc(
        "update_balance",
        {
            "bank_account_id": newTransaction.bankAccountId,
            "p_change": newTransaction.transferAmount
        }
    ).execute()
    return response.data


# Delete a transaction
def deleteTransaction(transactionId):
    response = (supabase.table("Transaction")
                .delete()
                .eq('transactionId', transactionId)
                .execute())
    return response

# Get transactions with categorization for a bank account
def getTransactionWithCategorization(appAccountId):
    response = (supabase.table("transaction_total_by_account")
                .select("*")
                .eq("appAccountId", appAccountId)
                .execute())
    return response.data

# Get transactions with categorization for a specific month/year
def getTransactionWithCategorizationMonthly(appAccountId, month, year):
    response = (supabase.rpc(
        "transaction_total_by_account_monthly",
        {
            "app_account_id": appAccountId,
            "select_year": year,
            "select_month": month,
        },
    ).execute())
    return response.data

# Get income and outgoing arrays for a date range
def getIncomeOutgoingArray(appAccountId, start_date:date, end_date:date):
    income = (supabase.table("Transaction")
              .select("transferAmount")
              .eq("appAccountId", appAccountId)
              .gte("transferDate", start_date.isoformat())
              .lt("transferDate", end_date.isoformat())
              .gt("transferAmount", 0)
              .order("transferDate", desc=True)
              .execute()).data
    outgoing = (supabase.table("Transaction")
                .select("transferAmount")
                .eq("appAccountId", appAccountId)
                .gte("transferDate", start_date.isoformat())
                .lt("transferDate", end_date.isoformat())
                .lt("transferAmount", 0)
                .order("transferDate", desc=True)
                .execute()).data
    print(income)
    print(outgoing)
    # return {"income_array": [float(income["transferAmount"]) for x in income], "outgoing_array": [abs(float(x["transferAmount"])) for x in outgoing]}
#get outflow and inflow summary for a user account
def getExpenseSummary(appAccountId):
    response = (supabase.table("expense_summary")
        .select("totalInflow,totalOutflow")
        .eq("appAccountId", appAccountId)
        .execute())
    return response.data

#get outflow and inflow summary for a user account in a date range
def getExpenseSummaryInRange(start_date,end_date,appAccountId):
    response = (supabase.rpc("expense_summary_in_range",
                             {"appaccountid": appAccountId,
                              "end_date": end_date,
                              "start_date": start_date,
                              })
                            .execute())
    return response.data

# Get total transfer amount for a user account
def getTotalTransferAmount(app_account_id):
    data = getExpenseSummary(app_account_id)
    if not data:
        return 0.0
    total_outflow = data[0].get("totalOutflow") if isinstance(data[0], dict) else None
    return float(total_outflow or 0.0)

#get total transfer amount for a user account in a date range
def getTotalTransferAmountInRange(app_account_id, start_date, end_date):
    data = getExpenseSummaryInRange(start_date, end_date, app_account_id)
    if not data:
        return 0.0
    total_outflow = data.get("totalOutflow") if isinstance(data, dict) else None
    return float(total_outflow or 0.0)

#get bank account id for a user account
def getBankAccountIdFromDatabase(appAccountId):
    response = (supabase.table("BankAccount")
                .select("bankAccountId")
                .eq("appAccountId", appAccountId)
                .eq("bankName", "MANUAL")
                .execute())
    if(len(response.data) == 0):
        return (supabase.table("BankAccount")
                .select("bankAccountId")
                .eq("appAccountId", appAccountId)
                .execute()).data[0]["bankAccountId"]
    return response.data[0]["bankAccountId"]

#get goal
def getGoalFromDatabase(appAccountId):
    response = (supabase.table("Goal")
                .select("*")
                .eq("appAccountId", appAccountId)
                .execute())
    return response.data
#contribute to goal
def addCurrentAmountToGoal(goalId,appAccountId,amountAdded:float):
    try:
        response = (supabase.table("Goal")
                    .select("currentAmount")
                    .eq("goalId", goalId)
                    .eq("appAccountId", appAccountId)
                    .execute())
        goal_data = response.data or []
        if not goal_data:
            return None

        previous_amount = float(goal_data[0].get('currentAmount') or 0)
        (supabase.table("Goal")
                    .update({"currentAmount": previous_amount + amountAdded})
                    .eq("goalId", goalId)
                    .eq("appAccountId", appAccountId)
                    .execute())
    except Exception:
        traceback.print_exc()

def updateGoalToDatabase(goalId, appAccountId, goal_data: dict):
    try:
        update_payload = {}
        if 'goalName' in goal_data:
            update_payload['goalName'] = goal_data['goalName']
        if 'targetAmount' in goal_data:
            update_payload['targetAmount'] = goal_data['targetAmount']
        if 'targetDate' in goal_data:
            target_date = goal_data['targetDate']
            if isinstance(target_date, str):
                try:
                    dt = datetime.fromisoformat(target_date.replace('Z', '+00:00'))
                    update_payload['targetDate'] = dt.date().isoformat()
                except Exception:
                    update_payload['targetDate'] = target_date
            else:
                update_payload['targetDate'] = target_date

        if update_payload:
            (supabase.table("Goal")
                .update(update_payload)
                .eq("goalId", goalId)
                .eq("appAccountId", appAccountId)
                .execute())
    except Exception:
        traceback.print_exc()

#add a new goal
def addNewGoal(appAccountId,newGoal:schema.Goal):
    try:
        supabase.table("Goal").upsert({
          "appAccountId":appAccountId,
          "goalName":newGoal.goalName,
          "targetAmount":newGoal.targetAmount,
          "currentAmount":newGoal.currentAmount,
          "targetDate":newGoal.targetDate.isoformat()
        }).execute()
    except Exception:
        traceback.print_exc()
# Delete current goal
def deleteGoalFromDatabase(goal_id):
    try:
        (supabase.table("Goal")
         .delete()
         .eq("goalId",goal_id)
         .execute())
    except Exception:
        traceback.print_exc()

# Get Notification from datbase
def getNotificationFromDatabase(isForInsight:bool,appAccountId,start_date ="",end_date = ""):
    if(isForInsight==False):
        if(start_date == "" and end_date == ""):
            response = (supabase.table("Notification")
                        .select("*")
                        .eq("appAccountId", appAccountId)
                        .execute())
        else:
            response = (supabase.table("Notification")
                        .select("*")
                        .gte("notificationCreatedAt",start_date)
                        .lte("notificationCreatedAt",end_date)
                        .order('notificationCreatedAt',desc=False)
                        .eq("appAccountId", appAccountId)
                        .execute())
    else:
        if(start_date == "" and end_date==""):
            response = (supabase.table("Notification")
            .select('*')
            .eq("appAccountId", appAccountId)
            .execute())
        
        else:
            response = ((supabase.table("Notification")
            .select("notificationType","notificationTitle","notificationMessage","notificationCreatedAt")
            .gte("notificationCreatedAt")
            .lte("notificationCreatedAt")
            .order('notificationCreatedAt',desc=False)
            .eq("appAccountId", appAccountId)
            .execute()))
    return response.data
# Store Notification from database
def storeNotificationToDatabase(appAccountId,notification:schema.Notification):
    try:
        response = (supabase.table("Notification")
                    .upsert({
                        "appAccountId":appAccountId,
                        "notificationType":notification.notificationType,
                        "notificationTitle":notification.notificationTitle,
                        "notificationMessage":notification.notificationMessage,
                    })
                    .execute())
        return response.data
    except Exception:
        traceback.print_exc()

def markAllNotifications(appAccountId):
    try:
        response = (supabase.table("Notification")
                    .update({"notificationIsRead": True})
                    .eq("appAccountId", appAccountId)
                    .execute())
        return response.data
    except Exception as exc:
        print(exc)
        return []

def storeInsightToDatabase(current_insight):
    try:
        (supabase.table("Insight")
            .upsert({
                "insightId":current_insight.insightId,
                "appAccountId":current_insight.appAccountId,
                "category":current_insight.category,
                "insightContent":current_insight.insightContent
            })
            .execute())
    except Exception:
        print(Exception)

def getInsightFromDatabase(app_account_id):
    response =(supabase.table("Insight")
               .select("category","insightContent","insightCreatedAt")
               .eq("appAccountId",app_account_id)
                .gte("insightCreatedAt")
                .lte("insightCreadtAt")
                .order('insightCreadtAt',desc=False)
               .execute())
    return response.data
