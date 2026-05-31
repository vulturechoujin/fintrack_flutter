from fastapi import WebSocket,WebSocketDisconnect,Header,Request,BackgroundTasks
from services.plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass,getPlaidAccountId,fireItemWebhook #
from schema.class_schema import Transaction,PlaidAccount
from database.database import supabase
from database.database_operations import getAccountBalanceFromDatabase,getLastThreeTransactionInDatabase
from algo.caculate_balance import updateBalanceAfterSyncing
from algo.extract_transaction_data import extract_transaction_data
from algo.process_sync_request import process_sync_request
#Websocket and RestfulAPI
connections = []
#initializing frontend
def init_frontend(app):
    @app.post('/create-plaid-account')
    def createPlaidAccount(x_user_id:str = Header(None)):
        app_account_id = x_user_id
        plaid_account = getPlaidAccountInformationInClass()
        response = supabase.table("PlaidAccount").upsert(
            {"appAccountId": app_account_id,
                "plaidAccountChecking":plaid_account.plaidAccountChecking,
            "plaidAccessTokenEncrypted": plaid_account.plaidAccessTokenEncrypted,
            "balance": 5000}, on_conflict="plaidAccountChecking",ignore_duplicates = True
            ).execute()
        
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
        # plaid_account_id = getPlaidAccountId()
        # balance = getAccountBalanceFromDatabase(plaid_account_id)
        # return balance#to be replace latter
        return 5000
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