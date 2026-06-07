from fastapi import WebSocket,WebSocketDisconnect,Header,Request,BackgroundTasks
from services.plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass,getPlaidAccountId,fireItemWebhook #
from schema.class_schema import Transaction,PlaidAccount
from database.database import supabase
from database.database_operations import getAccountBalanceFromDatabase,getLastThreeTransactionInDatabase
from algo.caculate_balance import updateBalanceAfterSyncing
from algo.extract_transaction_data import extract_transaction_data
from algo.process_sync_request import process_sync_request
from plaid.model.item_public_token_exchange_request import ItemPublicTokenExchangeRequest
from services.plaid_api import client, sandbox_create_access_token
from plaid.model.accounts_get_request import AccountsGetRequest
from database.database_operations import getAccessTokenInDatabase,getAlltransactionsInDatabase,getAccessTokenInDatabaseFromItem
#Websocket and RestfulAPI
connections = []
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

            supabase.table("PlaidAccount").upsert(
                {"appAccountId": app_account_id,
                "plaidAccountChecking": plaid_account_checking,
                "plaidAccessTokenEncrypted": access_token,
                "plaidItemId":plaid_item_id,
                "balance": balance}, on_conflict="plaidAccountChecking",ignore_duplicates = True
                ).execute()
        except Exception as e:
            return {"error": str(e)};
        
    @app.get('/get-transaction')
    def getTransaction(x_user_id:str = Header(None)):
        access_token = getAccessTokenInDatabase(x_user_id)
        process_sync_request(access_token)
        fireItemWebhook(access_token) 
        listOfTransaction = getAlltransactionsInDatabase()
        return listOfTransaction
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
    #web socket endpoint
    @app.websocket('/ws')
    async def plaid_webhook(websocket:WebSocket):
        await websocket.accept()
        try:
            connections.append(websocket)
            while True:
                await websocket.receive_text()
        except WebSocketDisconnect:
            connections.remove(websocket)
            print("Client disconnected")
    @app.post('/plaid/webhook')
    async def webhook(request:Request):
        data = await request.json()
        print("webhook received",data)
        plaidItemId = data["item_id"]
        access_token = getAccessTokenInDatabaseFromItem(plaidItemId)
        new_balance = process_sync_request(access_token)
        for connection in connections:
            await connection.send_json({"type":"balance_update","new_balance":new_balance})
            # await connection.send_json({"type":"transaction_update","new_transaction":"something"})#to be added later
        return {"ok":True}