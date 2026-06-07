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
def getAlltransactionsInDatabase():
    response = (supabase.table("Transaction")
                .select("*")
                .execute())
    # print(response)
    return response.data

#get last 3 transactions
def getLastThreeTransactionInDatabase():
    response = (supabase.table("Transaction")
                .select("*")
                .order('transferDate',desc=True)
                .limit(3)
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
    print(plaidAccountChecking)
    response = (supabase.table("PlaidAccount")
                .select("cursor")
                .eq("plaidAccountChecking", plaidAccountChecking)
                .execute())
    return response.data[0]["cursor"]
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
