from fastapi import WebSocket,WebSocketDisconnect,Header,Request,BackgroundTasks
from services.plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass,getPlaidAccountId,fireItemWebhook #
from schema.class_schema import Transaction,PlaidAccount
from database.database import supabase
from database.database_operations import getAccountBalanceFromDatabase,getLastThreeTransactionInDatabase
from algo.caculate_balance import updateBalanceAfterSyncing
from algo.extract_transaction_data import extract_transaction_data
from algo.process_sync_request import process_sync_request
from plaid.model.item_public_token_exchange_request import ItemPublicTokenExchangeRequest
from services.plaid_api import client
from plaid.model.accounts_get_request import AccountsGetRequest
#Websocket and RestfulAPI
connections = []
#initializing frontend
def init_frontend(app):
    @app.post('/create-plaid-account')
    async def createPlaidAccount(request: Request, x_user_id:str = Header(None)):
        try:
            data = await request .json();
            public_token = data["public_token"]
            app_account_id = x_user_id

            exchange_request = ItemPublicTokenExchangeRequest(public_token=public_token);
            exchange_response = client.item_public_token_exchange(exchange_request)
            access_token = exchange_response["access_token"]

            plaid_account_checking = getPlaidAccountId();

            accounts_response = client.accounts_get(AccountsGetRequest(access_token=access_token))
            accounts = accounts_response['accounts']
            balance = 0;
            for account in accounts:
                if account['account_id'] == plaid_account_checking:
                    balance = account['balances']['current']
                    break

            supabase.table("PlaidAccount").upsert(
                {"appAccountId": app_account_id,
                "plaidAccountChecking": plaid_account_checking,
                "plaidAccessTokenEncrypted": access_token,
                "balance": balance}, on_conflict="plaidAccountChecking",ignore_duplicates = True
                ).execute()
        except Exception as e:
            return {"error": str(e)};
        
    @app.get('/get-transaction')
    def getTransaction():
        process_sync_request()
        fireItemWebhook() 
        listOfTransaction = getLastThreeTransactionInDatabase()
        return listOfTransaction
    @app.get('/get-institution')
    def getPlaidInstitution():
        return getInstitutionsNameById()    
    @app.get('/get-balance')
    def getBalance():
        plaid_account_id = getPlaidAccountId()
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
            print("Client disconnected")
    @app.post('/plaid/webhook')
    async def webhook(request:Request):
        data = await request.body()
        print("webhook received",data)
        new_balance = process_sync_request()
        print(new_balance)
        for connection in connections:
            await connection.send_json({"type":"balance_update","new_balance":new_balance})
        return {"ok":True}