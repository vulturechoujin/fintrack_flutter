from flask import jsonify #flask is a micro web framework for python, jsonify is used to convert python objects to json format
from plaid_api import transactionSync, getInstitutionsNameById
from class_schema import Transaction,PlaidAccount
#extract important data after transactionSync() request to store in database.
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
#initializing frontend
def init_frontend(app):
    @app.route('/get-transaction',methods=['GET'])
    def getTransaction():
        added = transactionSync()
        added = extract_transaction_data(added)
        addedInDictForm = [obj.__dict__ for obj in added];
        return jsonify(addedInDictForm)
    @app.route('/get-accountid',methods=['GET'])
    def getPlaidInstitution():
        return getInstitutionsNameById()    
    @app.route('/get-balance',methods=['GET'])
    def getBalance():
        return jsonify(1005.0)#to be replace latter
    