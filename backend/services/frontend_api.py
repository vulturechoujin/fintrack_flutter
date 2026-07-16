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
    @app.delete('/transaction')
    def deleteTransaction(transactionId,x_user_id:str = Header):
        try:
            database.deleteTransaction(transactionId)
        except Exception:
            print(Exception)
    @app.put("/transaction")
    async def update_item(request: Request,x_user_id:str = Header):
        transactionInJson = request.json()
        transaction = schema.Transaction.from_json(transactionInJson)
        try:
            database.updateTransactionInDatabase(transaction)
        except Exception:
            print(Exception)

    @app.get('/transaction/categories')
    def getTransactionInGroup(month=0, year=0, x_user_id: str = Header(None)):
        if month == 0:
            transaction_category = database.getTransactionWithCategorization(x_user_id)
            category_summary: list[schema.CategorySummary] = []
            for item in transaction_category or []:
                category_summary.append(schema.CategorySummary.from_json(item))
            print(category_summary)
            return category_summary
        else:
            previous_month = month - 1
            previous_year = year
            if previous_month == 0:
                previous_month = 12
                previous_year = year - 1

            transaction_category_last_month = database.getTransactionWithCategorizationMonthly(x_user_id, previous_month, previous_year)
            transaction_category_this_month = database.getTransactionWithCategorizationMonthly(x_user_id, month, year)

            category_summary_this_month: list[schema.CategorySummary] = []
            category_summary_last_month: list[schema.CategorySummary] = []
            previous_category_expense: dict[str, float] = {}

            for item in transaction_category_last_month or []:
                summary = schema.CategorySummary.from_json(item)
                category_summary_last_month.append(summary)
                previous_category_expense[summary.category] = float(summary.total)

            for item in transaction_category_this_month or []:
                summary = schema.CategorySummary.from_json(item)
                previous_total = previous_category_expense.get(summary.category)
                if previous_total is not None and previous_total != 0:
                    summary.monthOverMonthChange = (float(summary.total) - previous_total) / previous_total
                else:
                    summary.monthOverMonthChange = 0.0
                category_summary_this_month.append(summary)
            return category_summary_this_month
        
    @app.get('/balance')
    def getBalance(x_user_id:str = Header(None)):
        app_account_id = x_user_id
        balance = database.getAccountBalanceFromDatabase(app_account_id)
        return balance

    @app.get('/v1/large-payload')
    def getLargePayload(x_user_id: str = Header(None)):
        app_account_id = x_user_id
        today = date.today()
        start_date = today.replace(day=1).isoformat()
        end_date = today.isoformat()

        list_of_transaction = database.getTransactionInRange(app_account_id, start_date, end_date)
        month_change_category: dict[str, list[dict]] = {}

        for transaction in list_of_transaction or []:
            category = transaction.get("category")
            month_change_category.setdefault(category, []).append(transaction)

        return {'monthly-transaction':month_change_category}
    @app.get('/cash-flow')
    def getIncome(start_date="",end_date="",x_user_id:str = Header(None)):
        app_account_id = x_user_id
        if(start_date=="" and end_date == ""):
            data = database.getExpenseSummary(app_account_id)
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
        data = parse_transaction(pdf)
        upload_transaction_and_bank_to_dabase(data,app_account_id,file.filename)
        return {"filename": file.filename}
