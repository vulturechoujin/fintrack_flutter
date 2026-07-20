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
import json
import utils.gemini_query as gemini_query
import algo.financial_warning as fin_alert
UPLOAD_DIR = 'C:/Users/duong/Project/FinancialTracking-flutter/fintrack_flutter/backend/utils'
os.makedirs(UPLOAD_DIR, exist_ok=True)
connections = {} #connections = {app_account_id:Websocket}
#initializing frontend
def init_frontend(app):
    @app.get('/transaction')
    async def getTransaction(start_date="",end_date="",
                            limit:int = 0,offset:int = 0,
                            x_user_id:str = Header(None)):
        listOfTransaction = None
        appAccountId = x_user_id
        print(appAccountId)
        if(start_date == "" and end_date == ""):
            if(limit == 0):
                listOfTransaction = database.getTransactionInDatabase(appAccountId)
            else:
                listOfTransaction = database.getTransactionInRange(appAccountId,start_date,end_date,limit,offset)
        else:
            listOfTransaction = database.getTransactionInRange(appAccountId,start_date,end_date)
        #Check null value
        if(listOfTransaction == None):
            listOfTransaction = []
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
        list_of_notifications = fin_alert.spending_alert(x_user_id)
        if(len(list_of_notifications)!= 0):
            print(list_of_notifications)
            # await connections[app_account_id].send_json({"type":"notification","data":list_of_notifications})
    @app.delete('/transaction/{transaction_id}')
    def deleteTransaction(transaction_id:str,x_user_id:str = Header(None)):
        try:
            database.deleteTransaction(transaction_id)
        except Exception:
            print(Exception)
    @app.put("/transaction")
    async def update_item(request: Request,x_user_id:str = Header(None)):
        transactionInJson = request.json()
        transaction = schema.Transaction.from_json(transactionInJson)
        try:
            database.updateTransactionInDatabase(transaction)
        except Exception:
            print(Exception)

    @app.get('/v2/transaction/categories')
    def getTransactionInGroup(month=0, year=0, x_user_id: str = Header(None)):
        if month == 0:
            transaction_category = database.getTransactionWithCategorization(x_user_id)
            category_summary: list[schema.CategorySummary] = []
            for item in transaction_category or []:
                category_summary.append(schema.CategorySummary.from_json(item))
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
        income = None
        outgoing = None
        if(start_date=="" and end_date == ""):
            data = database.getExpenseSummary(app_account_id)
            if(len(data)==0):
                income = Decimal(0.00)
                outgoing = Decimal(0.00)
            else:
                income =data[0]['totalInflow']
                outgoing = data[0]['totalOutflow']
            return {"income":income,"outgoing":outgoing}
        else:
            data  = database.getExpenseSummaryInRange(start_date,end_date,app_account_id)
            array_data = database.getIncomeOutgoingArray(app_account_id,start_date,end_date)
            income = data['totalInflow']
            outgoing = data['totalOutflow']
            outgoing_array = array_data['income_array']
            income_array = array_data['outgoing_array']
            if(income == None):
                income = Decimal(0.00)
            if(outgoing == None):
                outgoing = Decimal(0.00)
            if(outgoing_array == None):
                outgoing_array = []
            if(income_array == None):
                income_array = []
            return {"outgoing":outgoing,"income":income,"outgoing_array":outgoing_array,"income_array":income_array}
        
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

    @app.get("/goals")
    def get_goal(x_user_id:str = Header(None)):
        app_account_id = x_user_id
        listOfGoal = database.getGoalFromDatabase(app_account_id)
        return listOfGoal
    @app.patch("v1/goals/{goal_id}")
    async def add_value_to_current_amount(request:Request,goal_id:str, x_user_id:str=Header(None)):
        app_account_id = x_user_id
        requestInJson = await request.json()
        amount_added = requestInJson['amount']
        try:
            database.addCurrentAmountToGoal(goal_id,app_account_id,amount_added)
        except Exception:
            print(Exception)
    @app.post("v1/goals")
    async def create_new_goal(request:Request,x_user_id:str = Header(None)):
        try:
            newGoalInJson = await request.json()
            newGoal = schema.Goal.from_json(newGoalInJson)
            database.addNewGoal(x_user_id,newGoal)
        except Exception:
            print(Exception)
    @app.delete("v1/goals")
    async def delete_goal(goal_id:str,x_user_id:str = Header(None)):
        try:
            database.deleteGoalFromDatabase(goal_id)
        except Exception:
            print(Exception)
    @app.get("/notifications")
    def get_notification(x_user_id:str = Header(None)):
        listOfNotification = database.getNotificationFromDatabase(False,x_user_id)
        return listOfNotification

    @app.patch("/notifications/mark-read")
    def mark_all_notifications(app_account_id: str, x_user_id: str = Header(None)):
        target_account_id = app_account_id or x_user_id
        try:
            database.markAllNotifications(target_account_id)
            return {"message": "success"}
        except Exception as exc:
            print(exc)
            return {"message": "failed"}

    @app.post("/notifications")
    async def store_notification(request:Request,x_user_id:str = Header(None)):
        notificationInJson = await request.json()
        notification  = schema.Notification.from_json(notificationInJson)
        database.storeNotificationToDatabase(x_user_id,notification)
    @app.get("/insight")
    def getAiInsight(start_date:str,end_date:str,x_user_id:str = Header(None)):
        listOfNotification = database.getNotificationFromDatabase(True,x_user_id,start_date,end_date)
        listOfNotificationInString = ' '.join(json.dump(notificationInJson) for notificationInJson in listOfNotification)
        print(listOfNotificationInString)
        # gemini_response = gemini_query.query_json_spending_analysis(listOfInsightInString)
        # new_insight = schema.Insight("",x_user_id,)
        return listOfNotificationInString
    @app.websocket('/ws')
    async def notification(websocket:WebSocket):
        app_account_id = None
        try:
            while True:
                data = await websocket.receive_json()
                app_account_id = data["app_account_id"]
                connections[app_account_id] = websocket
        except WebSocketDisconnect:
            if(app_account_id in connections):
                del connections[app_account_id]
            print("Client disconnected")
