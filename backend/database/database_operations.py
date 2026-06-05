import os
from database.database import supabase
#Client type
#get account balance
def getAccountBalanceFromDatabase(plaidAccountChecking):
    response = (supabase.table("PlaidAccount")
                .select("balance")
                .eq("plaidAccountChecking",plaidAccountChecking)
                .execute())
    return response.data[0]["balance"]
#updating account balance
def updateAccountBalanceInDatabase(plaidAccountChecking, balance):
    response = (supabase.table("PlaidAccount")
                .update({"balance": balance})
                .eq("plaidAccountChecking", plaidAccountChecking)
                .execute())
    # print(response)
    return response

#get all transactions
def getAlltransactionsInDatabase(plaidAccountChecking):
    response = (supabase.table("Transaction")
                .select("*")
                .eq("plaidAccountChecking",plaidAccountChecking)
                .order('transferDate',desc=True)
                .execute())
    # print(response)
    return response.data

#get last 5 transactions
def getLastFiveTransactionInDatabase(plaidAccountChecking):
    response = (supabase.table("Transaction")
                .select("*")
                .eq("plaidAccountChecking",plaidAccountChecking)
                .order('transferDate',desc=True)
                .order('createdAt',desc=True)
                .limit(5)
                .execute())
    return response.data

#get transactions according to week
def getTransactionInWeek(plaidAccountChecking,week_start,week_end):
    response = (supabase.table("Transaction")
                .select("*")
                .eq("plaidAccountChecking"),plaidAccountChecking
                .gte("transferDate",week_start.isoformat())
                .lt("transferDate",week_end.isoformat())
                .execute())
    return response.date

#get transactions in group
def getTransactionInGroup(plaidAccountChecking):
    response = (supabase.table("CategorySummary")
                .select("*")
                .eq("plaidAccountChecking",plaidAccountChecking)
                .execute())
    return response.data
#get transaction amount
def getTransferAmount(plaidAccountChecking):
    response = (supabase.table("Transaction")
                .select("transferAmount")
                .eq("plaidAccountChecking",plaidAccountChecking)
                .execute())
    return response.data
#store a new transaction
def storeTransactionToDatabase(plaidAccountId, amount, date, merchant, category):
    response = (supabase.table("Transaction")
                .insert({
                    "plaidAccountId": plaidAccountId,
                    "amount": amount,
                    "date": date,
                    "merchant": merchant,
                    "category": category
                })
                .execute())
    return response.data
# Editing a transaction amount
def editTransactionAmountInDatabase(transactionId, newAmount):
    response = (supabase.table("Transaction")
                .update({"amount": newAmount})
                .eq("id", transactionId)
                .execute())
    print(response)
# Getting Plaid Account Cursor for Plaid Sync
def getPlaidAccountCursorInDatabaes(plaidAccountChecking=""):
    try:
        print(plaidAccountChecking)
        response = (supabase.table("PlaidAccount")
                    .select("cursor")
                    .eq("plaidAccountChecking", plaidAccountChecking)
                    .execute())
        return response.data[0]["cursor"]
    except Exception:
        print(Exception)
#Updating cursor
def updatePlaidAccountCursorInDatabase(cursor,plaidAccountChecking):
    response  = (supabase.table("PlaidAccount")
                 .update({"cursor":cursor})
                 .eq("plaidAccountChecking",plaidAccountChecking)
                 .execute())
    # print(response)

#get access token
def getAccessTokenInDatabase(appAccountId):
    response = (supabase.table("PlaidAccount")
                .select("plaidAccessTokenEncrypted")
                .eq("appAccountId", appAccountId)
                 .execute())
    return response.data[0]["plaidAccessTokenEncrypted"]

#get access token from item_id
def getAccessTokenInDatabaseFromItem(plaidItemId):
    response = (supabase.table("PlaidAccount")
                .select("plaidAccessTokenEncrypted")
                .eq("plaidItemId", plaidItemId)
                 .execute())
    return response.data[0]["plaidAccessTokenEncrypted"]

#get app account id from item_id
def getAppAccountIdInDatabaseFromItem(plaidItemId):
    response = (supabase.table("PlaidAccount")
                .select("appAccountId")
                .eq("plaidItemId", plaidItemId)
                 .execute())
    return response.data[0]["appAccountId"]
 
 #get data with categorization
def getTransactionWithCategorization(plaidAccountChecking):
    response = (supabase.table("Transaction")
                .select("*")
                .eq("plaidAccountChecking", plaidAccountChecking)

                .execute())
 