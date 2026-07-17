import os
from database.database import supabase
from datetime import date
import schema.class_schema as schema
from datetime import datetime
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
            .gte("transferDate",datetime.fromisoformat(start_date))
            .lte("transferDate", datetime.fromisoformat(end_date))
            .order('transferDate',desc=True)
            .execute())
    return response.data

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
                .insert({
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

# Edit a transaction amount
def updateTransactionInDatabase(transaction:schema.Transaction):
    response = (supabase.table("Transaction")
                .update({"transferAmount": newAmount})
                .eq("transactionId", transactionId)
                .execute())
    print("Updated transaction:", response.data)
    return response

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
def getIncomeOutgoingArray(appAccountId, start_date, end_date):
    income = (supabase.table("Transaction")
              .select("transferAmount")
              .eq("appAccountId", appAccountId)
              .gte("transferDate", start_date)
              .lt("transferDate", end_date)
              .gt("transferAmount", 0)
              .order("transferDate", desc=True)
              .execute()).data
    outgoing = (supabase.table("Transaction")
                .select("transferAmount")
                .eq("appAccountId", appAccountId)
                .gte("transferDate", start_date)
                .lt("transferDate", end_date)
                .lt("transferAmount", 0)
                .order("transferDate", desc=True)
                .execute()).data
    print(income)
    print(outgoing)
    # return {"income_array": [float(income["transferAmount"]) for x in income], "outgoing_array": [abs(float(x["transferAmount"])) for x in outgoing]}

def getExpenseSummary(appAccountId):
    response = (supabase.table("expense_summary")
        .select("totalInflow,totalOutflow")
        .eq("appAccountId", appAccountId)
        .execute())
    return response.data


def getExpenseSummaryInRange(start_date,end_date,appAccountId):
    response = (supabase.rpc("expense_summary_in_range",
                             {"appaccountid": appAccountId,
                              "end_date": end_date,
                              "start_date": start_date,
                              })
                            .execute())
    return response.data


def getTotalTransferAmount(app_account_id):
    data = getExpenseSummary(app_account_id)
    if not data:
        return 0.0
    total_outflow = data[0].get("totalOutflow") if isinstance(data[0], dict) else None
    return float(total_outflow or 0.0)


def getTotalTransferAmountInRange(app_account_id, start_date, end_date):
    data = getExpenseSummaryInRange(start_date, end_date, app_account_id)
    if not data:
        return 0.0
    total_outflow = data.get("totalOutflow") if isinstance(data, dict) else None
    return float(total_outflow or 0.0)


def getBankAccountIdFromDatabase(appAccountId):
    response = (supabase.table("BankAccount")
                .select("bankAccountId")
                .eq("appAccountId", appAccountId)
                .eq("bankName", "MANUAL")
                .execute())
    return response.data[0]["bankAccountId"]
