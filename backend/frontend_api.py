from flask import Flask,jsonify, request #Flask framework
from plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass,getPlaidAccountId #
from class_schema import Transaction,PlaidAccount
from database import supabase
from database_operations import getAccountBalanceFromDatabase
from algo.caculate_balance import updateBalanceAfterSyncing
from flask_socketio import SocketIO
#extract important data after transactionSync() request to store in database.
def extract_transaction_data(transactions,  app_account_id):
    checking_account_transaction = []
    checking_account_id = getPlaidAccountId()
    for transaction in transactions:
        if(transaction['account_id'] == checking_account_id):
            formattedTransaction = Transaction(
                "",
                transaction['transaction_id'],
                transaction['account_id'],
                app_account_id,
                transaction['amount'],
                transaction['iso_currency_code'],
                transaction['authorized_date'],
                transaction['personal_finance_category']['primary'],
            )
            checking_account_transaction.append(formattedTransaction)
    return checking_account_transaction

#initializing frontend
def init_frontend(app,socketio):
    @app.route('/create-plaid-account',methods = ['POST'])
    def cretePlaidAccount():
        app_account_id = request.headers.get('X-User-Id', 'default')
        plaid_account = getPlaidAccountInformationInClass()
        response = supabase.table("PlaidAccount").upsert(
            {"appAccountId": app_account_id,
                "plaidAccountChecking":plaid_account.plaidAccountChecking,
            "plaidAccessTokenEncrypted": plaid_account.plaidAccessTokenEncrypted,
            "balance": 5000}, on_conflict="plaidAccountChecking",ignore_duplicates = True
            ).execute()
        
    @app.route('/get-transaction',methods=['GET'])
    def getTransaction():
        # get user id
        app_account_id = request.headers.get('X-User-Id', 'default')
        plaid_account = getPlaidAccountInformationInClass()
        plaid_account_checking_id = plaid_account.plaidAccountChecking
        added = transactionSync(plaid_account_checking_id)
        added = extract_transaction_data(added, app_account_id)
        addedInJson = []
        for obj in added:
            objDictCopy = obj.__dict__.copy()
            objDictCopy.pop("transactionId", None)
            if objDictCopy.get("transferDate"):
                objDictCopy["transferDate"] = objDictCopy["transferDate"].isoformat()
            addedInJson.append(objDictCopy)
            # supabase.table("Transaction").upsert(objDictCopy, on_conflict="transactionId",ignore_duplicates=True).execute()
        # balance = getAccountBalanceFromDatabase(plaid_account_checking_id)
        # updateBalanceAfterSyncing(app_account_id,balance)
        return jsonify(addedInJson)
    @app.route('/get-institution',methods=['GET'])
    def getPlaidInstitution():
        return getInstitutionsNameById()    
    
    @app.route('/get-balance',methods=['GET'])
    def getBalance():
        plaid_account_id = getPlaidAccountId()
        return jsonify(getAccountBalanceFromDatabase(plaid_account_id))#to be replace latter
    
    @app.route('/plaid/webhook',methods=['POST'])
    #Webhook
    def plaid_webhook():
        socketio.emit("transaction", jsonify("transaction"))
    @socketio.on("connect")
    def handle_connect():
        print("Client connected")
