from flask import Flask,jsonify,Blueprint #flask is a micro web framework for python, jsonify is used to convert python objects to json format
from plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass
from class_schema import Transaction,PlaidAccount
from database import supabase
def extract_transaction_data(transactions):
    formattedTransactions = []
    for transaction in transactions:
        formattedTransaction = Transaction(
            transaction['transaction_id'],
            transaction['account_id'],
            "default",
            transaction['amount'],
            transaction['iso_currency_code'],
            transaction['authorized_date'],
            transaction['personal_finance_category']['primary'],
        )
        formattedTransactions.append(formattedTransaction)
    return formattedTransactions
def init_frontend(app):
    @app.route('/get-transaction',methods=['GET'])
    def getTransaction():
        plaid_account = getPlaidAccountInformationInClass()
        supabase.table("PlaidAccount").upsert(
            plaid_account.__dict__,
            on_conflict="plaidAccountId"
        ).execute()

        added = transactionSync()
        added = extract_transaction_data(added)
        addedInDictForm = [obj.__dict__ for obj in added];

        unique_account_ids = set(t['plaidAccountId'] for t in addedInDictForm)
        for account_id in unique_account_ids:
            supabase.table("PlaidAccount").upsert({
                "plaidAccountId": account_id,
                "appAccountId": None,
                "plaidAccessTokenEncrypted": None,
                "balance": None
            }, on_conflict="plaidAccountId").execute()

        supabase.table("Transaction").upsert(addedInDictForm, on_conflict="transactionId").execute()

        return jsonify(addedInDictForm)
    @app.route('/get-accountid',methods=['GET'])
    def getPlaidInstitution():
        return getInstitutionsNameById()    
    @app.route('/get-balance',methods=['GET'])
    def getBalance():
        return jsonify(1005.0)#to be replace latter
    