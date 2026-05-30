from fastapi import WebSocket,WebSocketDisconnect,Header,Request,BackgroundTasks
from plaid_api import transactionSync, getInstitutionsNameById, getPlaidAccountInformationInClass,getPlaidAccountId #
from class_schema import Transaction,PlaidAccount
from database import supabase
from database_operations import getAccountBalanceFromDatabase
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
    def getTransaction(x_user_id:str = Header(None)):
        # get user id
        app_account_id = x_user_id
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
        return (addedInJson[len(addedInJson)-3:len(addedInJson)])
    @app.get('/get-institution')
    def getPlaidInstitution():
        return getInstitutionsNameById()    
    
    @app.get('/get-balance')
    def getBalance():
        # plaid_account_id = getPlaidAccountId()
        # return jsonify(getAccountBalanceFromDatabase(plaid_account_id))#to be replace latter
        return 5000
    #web socket endpoint
    @app.websocket('/ws')
    async def plaid_webhook(websocket:WebSocket):
        await websocket.accept()
        try:
            connections.append(websocket)
            while True:
                await websocket.receive_text("something")
        except WebSocketDisconnect:
            connections.remove(websocket)
            print("Client disconnected")
    @app.post('/plaid/webhook')
    async def webhook(request:Request,background_tasks:BackgroundTasks):
        data = await request.body()
        print("webhook received",data)
        background_tasks.add_task(process_sync_request)
        new_balance = 4900
        for connection in connections:
            await connection.send_json({"type":"transaction_update","new_balance":new_balance})
        return {"ok":True}