from flask import Flask,jsonify, request #flask is a micro web framework for python, jsonify is used to convert python objects to json format
from plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass,getPlaidAccountId
from class_schema import Transaction,PlaidAccount
from database import supabase
from database_operations import getAccountBalanceFromDatabase
from algo.caculate_balance import updateBalanceAfterSyncing 
#extract important data after transactionSync() request to store in database.
def extract_transaction_data(transactions, plaid_account_id, app_account_id=""):
    checking_account_transaction = []
    checking_account_id = getPlaidAccountId()
    for transaction in transactions:
        formattedTransaction = Transaction(
            transaction['transaction_id'],
            plaid_account_id,
            app_account_id,
            transaction['amount'],
            transaction['iso_currency_code'],
            transaction['authorized_date'],
            transaction['personal_finance_category']['primary'],
        )
        if(formattedTransaction.plaidAccountId == checking_account_id):
            print("something")
            checking_account_transaction.append(formattedTransaction)
    return checking_account_transaction

def getTransaction():
    # get user id
    # app_account_id = request.headers.get('X-User-Id', 'default')
    app_account_id = "017fefd6-324e-4cba-8766-f08c1ffabe99"
    plaid_account = getPlaidAccountInformationInClass()
    response = supabase.table("PlaidAccount").upsert(
        {"appAccountId": app_account_id,
            "plaidAccountChecking":plaid_account.plaidAccountChecking,
        "plaidAccessTokenEncrypted": plaid_account.plaidAccessTokenEncrypted,
        "balance": 5000}
        ).execute()
    plaid_account_id = response.data[0]["plaidAccountId"]
    plaid_account_checking_id = response.data[0]["plaidAccountChecking"]
    added = transactionSync(plaid_account_checking_id)
    added = extract_transaction_data(added, app_account_id,plaid_account_id)
    addedInDictForm = []
    for obj in added:
        objDictCopy= obj.__dict__.copy()
        if objDictCopy.get("transferDate"):
            objDictCopy["transferDate"] = objDictCopy["transferDate"].isoformat()
        print(objDictCopy["transactionId"])
        addedInDictForm.append(objDictCopy)
    # supabase.table("Transaction").upsert(addedInDictForm, on_conflict="transactionId").execute()
    # balance = getAccountBalanceFromDatabase(plaid_account_checking_id)
    # updateBalanceAfterSyncing(app_account_id,balance)
    # return jsonify(addedInDictForm[len(addedInDictForm)-2:len(addedInDictForm)])

#initializing frontend
def init_frontend(app):
    # @app.route('/get-transaction',methods=['GET'])
    # def getTransaction():
    #     # get user id
    #     app_account_id = request.headers.get('X-User-Id', 'default')
    #     app_account_id = "017fefd6-324e-4cba-8766-f08c1ffabe99"
    #     plaid_account = getPlaidAccountInformationInClass()
    #     response = supabase.table("PlaidAccount").upsert(
    #         {"appAccountId": app_account_id,
    #             "plaidAccountChecking":plaid_account.plaidAccountChecking,
    #         "plaidAccessTokenEncrypted": plaid_account.plaidAccessTokenEncrypted,
    #         "balance": 5000}
    #         ).execute()
    #     plaid_account_checking_id = response.data[0]["plaidAccountChecking"]
    #     added = transactionSync(plaid_account_checking_id)
    #     added = extract_transaction_data(added, plaid_account_checking_id)
    #     addedInDictForm = []
    #     for obj in added:
    #         objDictCopy= obj.__dict__.copy()

    #         if objDictCopy.get("transferDate"):
    #             objDictCopy["transferDate"] = objDictCopy["date"].isoformat()
    #         print(objDictCopy)
    #         addedInDictForm.append(objDictCopy)
    #     supabase.table("Transaction").upsert(addedInDictForm, on_conflict="transactionId").execute()
    #     balance = getAccountBalanceFromDatabase(plaid_account_checking_id)
    #     updateBalanceAfterSyncing(app_account_id,balance)
    #     return jsonify(addedInDictForm[len(addedInDictForm)-2:len(addedInDictForm)])
    @app.route('/get-institution',methods=['GET'])
    def getPlaidInstitution():
        return getInstitutionsNameById()    
    @app.route('/get-balance',methods=['GET'])
    def getBalance():
        plaid_account_id = getPlaidAccountId()
        return jsonify(getAccountBalanceFromDatabase(plaid_account_id))#to be replace latter
    