from fastapi import WebSocket,WebSocketDisconnect,Header,Request,BackgroundTasks,FastAPI, UploadFile, File
from database.database import supabase
import database.database_operations as database
from datetime import date
import schema.class_schema as schema
from decimal import Decimal
import os
from pathlib import Path
from io import BytesIO
from utils.pdf_parser import parse_transaction
from algo.upload_to_database import upload_transaction_and_bank_to_dabase
from datetime import datetime, date
import json
import utils.gemini_query as gemini_query
import algo.financial_warning as fin_alert
import traceback
BASE_DIR = Path(__file__).resolve().parent.parent  # backend/services -> backend
UPLOAD_DIR = str(BASE_DIR / "utils")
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
    @app.post('/transaction') #for testing
    async def createTransaction(request:Request,x_user_id:str = Header(None)):
        try:
            app_account_id = x_user_id
            newTransactionPayload = await request.json()
            dt = datetime.fromisoformat(newTransactionPayload['transferDate'].replace("Z", "+00:00"))
            newTransactionPayload['transferDate'] = dt.date().isoformat()
            newTransaction =  schema.Transaction.from_json(newTransactionPayload)
            bankAccountId = database.getBankAccountIdFromDatabase(app_account_id)
            newTransaction.appAccountId = app_account_id
            newTransaction.bankAccountId = bankAccountId
            database.storeTransactionToDatabase(newTransaction)
            list_of_notifications:list[schema.Notification] = fin_alert.spending_alert(x_user_id)
            if(len(list_of_notifications)!= 0):
                list_of_notifications_in_json = []
                for new_notification in list_of_notifications:
                    list_of_notifications_in_json.append(new_notification.to_json())
                await connections.get(app_account_id).send_json({"type":"notification","data":list_of_notifications_in_json})
        except Exception:
            traceback.print_exc()
    @app.delete('/transaction/{transaction_id}')
    def deleteTransaction(transaction_id:str,x_user_id:str = Header(None)):
        try:
            database.deleteTransaction(transaction_id)
        except Exception:
            print(Exception)
    @app.patch("/transaction")
    async def update_transaction(request: Request,x_user_id:str = Header(None)):
        try:
            payload = await request.json()
            print(payload)
            database.updateTransactionInDatabase(payload)
        except Exception:
            print(dir(Exception))

    @app.get('/transaction/categories')
    def getTransactionInGroup(month:int=0, year:int=0, x_user_id: str = Header(None)):
        try:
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
                    previous_category_expense[summary.category] = summary.total

                for item in transaction_category_this_month or []:
                    summary = schema.CategorySummary.from_json(item)
                    previous_total = previous_category_expense.get(summary.category)
                    if previous_total is not None and previous_total != 0:
                        summary.monthOverMonthChange = Decimal (summary.total/previous_total)
                    else:
                        summary.monthOverMonthChange = Decimal("0.00")
                    category_summary_this_month.append(summary)
                print(category_summary_this_month)
                return category_summary_this_month
        except Exception:
            traceback.print_exc()
    @app.get('/balance')
    def getBalance(x_user_id:str = Header(None)):
        app_account_id = x_user_id
        balance = database.getAccountBalanceFromDatabase(app_account_id)
        return balance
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
            if(len(data) == 0):
                income = None
                outgoing = None
            else:
                income = data[0]['totalInflow']
                outgoing = data[0]['totalOutflow']
            income_array = array_data['income_array']
            outgoing_array = array_data['outgoing_array']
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
        # # Store the PDF only for testing
        # file_path = os.path.join(UPLOAD_DIR, file.filename)
        # with open(file_path, "wb") as f:
        #     f.write(pdf.getvalue())
        data = parse_transaction(pdf)
        upload_transaction_and_bank_to_dabase(data,app_account_id,file.filename)
        return {"filename": file.filename}
    @app.get("/goals")
    def get_goal(x_user_id:str = Header(None)):
        try:
            app_account_id = x_user_id
            listOfGoal = database.getGoalFromDatabase(app_account_id)
            return listOfGoal
        except Exception as e: print(e)
    @app.patch("/goals/{goal_id}")
    async def partial_update_goal(request:Request,goal_id:str, x_user_id:str=Header(None)):
        app_account_id = x_user_id
        requestInJson = await request.json()
        try:
            if 'amount' in requestInJson:
                amount_added = requestInJson['amount']
                database.addCurrentAmountToGoal(goal_id,app_account_id,amount_added)
            else:
                database.updateGoalToDatabase(goal_id, app_account_id, requestInJson)
        except Exception as e:
            traceback.print_exc()
            print(e)
    @app.post("/goals")
    async def create_new_goal(request:Request,x_user_id:str = Header(None)):
        newGoalInJson = await request.json()
        print(newGoalInJson)
        try:
            dt = datetime.fromisoformat(newGoalInJson['targetDate'].replace("Z", "+00:00"))
            newGoalInJson['targetDate'] = dt.date().isoformat()
            newGoal = schema.Goal.from_json(newGoalInJson)
            database.addNewGoal(x_user_id,newGoal)
        except Exception as e:
            print(e)
            print(repr(e))
            traceback.print_exc()
    @app.delete("/goals/{goal_id}")
    async def delete_goal(goal_id:str,x_user_id:str = Header(None)):
        try:
            database.deleteGoalFromDatabase(goal_id)
        except Exception:
            traceback.print_exc()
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
    @app.get("/ai/insight")
    def getAiInsight(x_user_id:str = Header(None)):
        try:
            listOfNotifications = fin_alert.spending_alert(x_user_id)
            listOfNotificationInString = "\n".join(
        f"The user has received a warning in {notification.notificationTitle}. Details: {notification.notificationMessage} times from 1$"
        for notification in listOfNotifications)
            gemini_response = gemini_query.query_json_spending_analysis(listOfNotificationInString)
            new_insight = schema.Insight(category='Suggestion',insightContent=gemini_response,insightCreatedAt=datetime.now())
            return new_insight.to_json()
        except Exception:
            traceback.print_exc()
    @app.websocket('/ws')
    async def accept_connection(websocket:WebSocket):
        try:
            await websocket.accept()
            app_account_id = None
            while True:
                data = await websocket.receive_json()
                app_account_id = data["app_account_id"]
                connections[app_account_id] = websocket
                #Test websocket 
                await connections[app_account_id].send_json({"type":"test","data":"Receive packet"})

        except WebSocketDisconnect:
            if(app_account_id in connections):
                del connections[app_account_id]
            print("Client disconnected")
        except Exception:
            traceback.print_exc()