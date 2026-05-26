from flask import Flask,jsonify, request #flask is a micro web framework for python, jsonify is used to convert python objects to json format
from plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass
from class_schema import Transaction,PlaidAccount
from database import supabase
from database_operations import get_account_balance
from algo.caculate_balance import updateBalanceAfterSyncing 
#extract important data after transactionSync() request to store in database.
def extract_transaction_data(transactions, app_account_id):
    formattedTransactions = []
    for transaction in transactions:
        formattedTransaction = Transaction(
            transaction['transaction_id'],
            transaction['account_id'],
            app_account_id,
            transaction['amount'],
            transaction['iso_currency_code'],
            transaction['authorized_date'],
            transaction['personal_finance_category']['primary'],
        )
        formattedTransactions.append(formattedTransaction)
    return formattedTransactions
#initializing frontend
def init_frontend(app):
    @app.route('/get-transaction',methods=['GET'])
    def getTransaction():
        #get user id
        app_account_id = request.headers.get('X-User-Id', 'default')

        plaid_account = getPlaidAccountInformationInClass()

        supabase.table("PlaidAccount").upsert(
            {"plaidAccountId": plaid_account.plaidAccountId,
            "appAccountId": app_account_id,
            "plaidAccessTokenEncrypted": plaid_account.plaidAccessTokenEncrypted,
            "balance": None},
            on_conflict="plaidAccountId"
        ).execute()

        added = transactionSync()
        added = extract_transaction_data(added, app_account_id)
        addedInDictForm = [obj.__dict__ for obj in added];

        #now pass actual user id into database
        unique_account_ids = set(t['plaidAccountId'] for t in addedInDictForm)
        for account_id in unique_account_ids:
            supabase.table("PlaidAccount").upsert({
                "plaidAccountId": account_id,
                "appAccountId": app_account_id,
                "plaidAccessTokenEncrypted": None,
                "balance": None
            }, on_conflict="plaidAccountId").execute()        
        supabase.table("Transaction").upsert(addedInDictForm, on_conflict="transactionId").execute()
        balance = getBalance()
        updateBalanceAfterSyncing(app_account_id,balance)
        return jsonify(addedInDictForm)
    @app.route('/get-accountid',methods=['GET'])
    def getPlaidInstitution():
        return getInstitutionsNameById()    
    @app.route('/get-balance',methods=['GET'])
    def getBalance():
        return jsonify(get_account_balance())#to be replace latter
    