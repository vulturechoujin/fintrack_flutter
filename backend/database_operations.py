import os
from database import supabase
#Client type
#get account balance
def getAccountBalanceFromDatabase(plaidAccountId):
    response = (supabase.table("PlaidAccount")
                .eq("plaidAccountId",plaidAccountId).select("balance")
                .execute())
    print(response)
    return response["data"][0]["balance"]
#updating account balance
def updateAccountBalanceInDatabase(plaidAccountId, balance):
    response = (supabase.table("PlaidAccount")
                .update({"balance": balance})
                .eq("plaidAccountId", plaidAccountId)
                .execute())
    print(response)
    return response

#get all transactions
def getAlltransactionsInDatabase():
    response = (supabase.table("Transaction")
                .select("*")
                .execute())
    print(response)
    return response["data"]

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
    print(response)
    return response["data"]

# Editing a transaction amount
def editTransactionAmountInDatabase(transactionId, newAmount):
    response = (supabase.table("Transaction")
                .update({"amount": newAmount})
                .eq("id", transactionId)
                .execute())
    print(response)

# Getting Plaid Account Cursor for Plaid Sync
def getPlaidAccountCursorInDatabaes(plaidAccountId):
    response = (supabase.table("PlaidAccount")
                .eq("plaidAccountId", plaidAccountId)
                .select("cursor")
                .execute())
    print(response)
    return response["data"][0]["cursor"]
def updatePlaidAccountCursorInDatabase(cursor,plaidAccountId):
    response  = (supabase.table("PlaidAccount")
                 .update({"cursor":cursor})
                 .eq("plaidAccountId",plaidAccountId)
                 .execute())
    print(response)
