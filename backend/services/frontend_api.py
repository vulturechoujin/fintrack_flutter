from fastapi import WebSocket,WebSocketDisconnect,Header,Request,BackgroundTasks,FastAPI, UploadFile, File
from database.database import supabase
import database.database_operations as database
from datetime import date
import schema.class_schema as schema
from decimal import Decimal
import os
from io import BytesIO
from utils.pdf_parser import parse_transaction
from algo.upload_to_database import upload_transaction_and_bank_to_dabase
from datetime import datetime, date
import shutil
UPLOAD_DIR = 'C:/Users/duong/Project/FinancialTracking-flutter/fintrack_flutter/backend/utils'
os.makedirs(UPLOAD_DIR, exist_ok=True)
#Websocket and RestfulAPI
# connections = {} #connections = {app_account_id:Websocket}
#initializing frontend
def init_frontend(app):
    # @app.post('/create-bank-account')
    # async def createBankAccount(request: Request, x_user_id:str = Header(None)):
    #     try:
    #         app_account_id = x_user_id
            
    #         response = supabase.table("BankAccount").insert({
    #             "appAccountId": app_account_id,
    #             "accountNumber": "",
    #             "accountName": "",
    #             "balance": 0.00
    #         }).execute()
    #         return response.data
    #     except Exception as e:
    #         return {"error": str(e)}
        
    @app.get('/transaction')
    async def getTransaction(start_date="",end_date="",
                            limit:int = 0,offset:int = 0,
                            x_user_id:str = Header(None)):
        listOfTransaction = []
        appAccountId = x_user_id
        print(appAccountId)
        if(start_date == "" and end_date == ""):
            if(limit == 0):
                listOfTransaction = database.getTransactionInDatabase(appAccountId)
            else:
                listOfTransaction = database.getTransactionInRange(appAccountId,start_date,end_date,limit,offset)
        else:
            listOfTransaction = database.getTransactionInRange(appAccountId,start_date,end_date)
        return listOfTransaction
    @app.post('/transaction/new') #for testing
    async def createTransaction(request:Request,x_user_id:str = Header(None)):
        app_account_id = x_user_id
        newTransactionPayload = await request.json()
        dt = datetime.fromisoformat(newTransactionPayload['transferDate'].replace("Z", "+00:00"))
        newTransactionPayload['transferDate'] = dt.date().isoformat()
        newTransaction =  schema.Transaction.from_json(newTransactionPayload)
        bankAccountId = database.getBankAccountIdFromDatabase(app_account_id)
        newTransaction.appAccountId = app_account_id
        newTransaction.bankAccountId = bankAccountId
        database.storeTransactionToDatabase(newTransaction)
    @app.post('/transaction/remove')
    def deleteTransaction(transactionId,x_user_id:str = Header):
        try:
            database.deleteTransaction(transactionId)
        except Exception:
            print(Exception)
    @app.post('/transaction/update')
    async def editTransaction(request: Request, x_user_id: str = Header(None)):
        newTransactionPayload = await request.json()
        newTransaction = schema.Transaction.from_json(newTransactionPayload)
        database.editTransactionInDatabase(newTransaction.transactionId, newTransaction.transferAmount)
        return {"status": "ok"}

    @app.get('/transaction/categories')
    def getTransactionInGroup(x_user_id: str = Header(None)):
        transaction_category = database.getTransactionWithCategorization(x_user_id)
        return transaction_category
    @app.get('/balance')
    def getBalance(x_user_id:str = Header(None)):
        app_account_id = x_user_id
        data = database.getAccountBalanceFromDatabase(app_account_id)
        if(len(data)==0):
            return 0.00
        else:
            return data[0]["balance"]
    @app.get('/cash-flow')
    def getIncome(start_date="",end_date="",x_user_id:str = Header(None)):
        app_account_id = x_user_id
        if(start_date=="" and end_date == ""):
            data = database.getExpenseSummary(app_account_id)
            print(data)
            if(len(data)==0):
                return {"outgoing":Decimal(0.00),"income":Decimal(0.00)}
            else:
                income =data[0]['totalInflow']
                outgoing = data[0]['totalOutflow']
                return {"outgoing":Decimal(outgoing),"income":Decimal(income)}
        else:
            data  = database.getExpenseSummaryInRange(start_date,end_date,app_account_id)
            array_data = database.getIncomeOutgoingArray(app_account_id,start_date,end_date)
            return {"outgoing":data['totalInflow'],"income":data['totalOutflow'],"outgoing_array":array_data["income_array"],"income_array":array_data["outgoing_array"]}
    @app.post("/upload")
    async def upload_pdf(x_user_id: str = Header(None),file: UploadFile = File(...)):
        app_account_id = x_user_id
        contents = await file.read()
        pdf = BytesIO(contents)
        # Store the PDF 
        file_path = os.path.join(UPLOAD_DIR, file.filename)
        with open(file_path, "wb") as f:
            f.write(pdf.getvalue())
        print(app_account_id)
        data = parse_transaction(pdf)
        upload_transaction_and_bank_to_dabase(data,app_account_id,file.filename)
        return {"filename": file.filename}
