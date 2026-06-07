from fastapi import WebSocket,WebSocketDisconnect,Header,Request,BackgroundTasks
from services.plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass,getPlaidAccountId,fireItemWebhook #
from schema.class_schema import Transaction,PlaidAccount
from database.database import supabase
from database.database_operations import getAccountBalanceFromDatabase,getTransactionsInDatabase,getTransactionInRange
from algo.caculate_balance import updateBalanceAfterSyncing
from algo.extract_transaction_data import extract_transaction_data
from algo.process_sync_request import process_sync_request
from plaid.model.item_public_token_exchange_request import ItemPublicTokenExchangeRequest
from services.plaid_api import client, sandbox_create_access_token, simulateCreateTransaction
from plaid.model.accounts_get_request import AccountsGetRequest
from database.database_operations import getAccessTokenInDatabase,getAlltransactionsInDatabase,getAccessTokenInDatabaseFromItem,getAppAccountIdInDatabaseFromItem, getTransferAmount,deleteTransaction
#Websocket and RestfulAPI
connections = {} #connections = {app_account_id:Websocket}
#initializing frontend
def init_frontend(app):
    @app.post('/create-plaid-account')
    async def createPlaidAccount(request: Request, x_user_id:str = Header(None)):
        try:
            app_account_id = x_user_id

            result = sandbox_create_access_token()
            access_token = result['access_token']
            plaid_item_id = result['item_id']
            plaid_account_checking = getPlaidAccountId(access_token)

            accounts_response = client.accounts_get(AccountsGetRequest(access_token=access_token))
            accounts = accounts_response['accounts']
            balance = None
            for account in accounts:
                if account['account_id'] == plaid_account_checking:
                    balance = account['balances']['current']
                    break
            transactionSync(access_token,plaid_account_checking)
            supabase.table("PlaidAccount").upsert(
                {"appAccountId": app_account_id,
                "plaidAccountChecking": plaid_account_checking,
                "plaidAccessTokenEncrypted": access_token,
                "plaidItemId":plaid_item_id,
                "balance": balance}, on_conflict="plaidAccountChecking",ignore_duplicates = True
                ).execute()
        except Exception as e:
            return {"error": str(e)};
        
    @app.get('/transaction')
    async def getTransaction(start_date="",end_date="",
                            limit:int = 50,offset:int = 0,
                            x_user_id:str = Header(None)):
        access_token = getAccessTokenInDatabase(x_user_id)
        plaid_account_checking = getPlaidAccountId(access_token)
        listOfTransaction = []
        if(start_date == "" and end_date == ""):
            listOfTransaction = getTransactionsInDatabase(plaid_account_checking,limit,offset)
            print(listOfTransaction)
        else:
            listOfTransaction = getTransactionInRange(plaid_account_checking,start_date,end_date)
            print(listOfTransaction)
        return listOfTransaction
    @app.post('/transaction/new') #for testing
    def newTransaction(x_user_id:str = Header(None)):
        access_token = getAccessTokenInDatabase(x_user_id)
        simulateCreateTransaction(access_token) 
        fireItemWebhook(access_token)
    @app.post('/transaction/remove')
    def deleteTransaction(transactionId,x_user_id:str = Header):
        try:
            deleteTransaction(transactionId)
        except Exception:
            print(Exception)
    @app.post('/transaction/update')
    #web socket endpoint    
    @app.get('/transaction/categories')
    def getTransactionInGroup(x_user_id:str = Header(None)):
        access_token = getAccessTokenInDatabase(x_user_id)
        plaid_account_checking = getPlaidAccountId(access_token)
        transactionInGroup = getTransactionInGroup(plaid_account_checking)
        print(transactionInGroup)
    @app.get('/get-institution')
    def getPlaidInstitution(x_user_id:str = Header(None)):
        access_token = getAccessTokenInDatabase(x_user_id)
        return getInstitutionsNameById(access_token)    
    @app.get('/get-balance')
    def getBalance(x_user_id:str = Header(None)):
        access_token = getAccessTokenInDatabase(x_user_id)
        plaid_account_id = getPlaidAccountId(access_token)
        balance = getAccountBalanceFromDatabase(plaid_account_id)
        return balance#to be replace latter
    @app.get('/income-and-outgoing')
    def getIncome(x_user_id:str = Header(None)):
        access_token = getAccessTokenInDatabase(x_user_id)
        plaid_account_id = getPlaidAccountId(access_token)
        transferAmountArray = getTransferAmount(plaid_account_id)
        income = 0
        for transferAmount in  transferAmountArray:
            if(transferAmount>0):
                outgoing+=transferAmount
            else:
                income+=transferAmount
        return {"outgoing":outgoing,"income":income}
    @app.websocket('/ws')
    async def plaid_webhook(websocket:WebSocket):
        await websocket.accept()
        app_account_id = None
        try:
            while True:
                data = await websocket.receive_json()
                app_account_id  = data["app_account_id"]
                connections[app_account_id] = websocket
        except WebSocketDisconnect:
            if app_account_id in connections:
                del connections[app_account_id]
            print("Client disconnected")
    @app.post('/plaid/webhook')
    async def webhook(request:Request):
        data = await request.json()
        print("webhook received",data)
        plaidItemId = data["item_id"]
        access_token = getAccessTokenInDatabaseFromItem(plaidItemId)
        app_account_id = getAppAccountIdInDatabaseFromItem(plaidItemId)
        await connections[app_account_id].send_json({"type":"sync_started"})
        await  connections[app_account_id].send_json({"type":"sync_complete"})
        await process_sync_request(access_token)
        return {"ok":True}