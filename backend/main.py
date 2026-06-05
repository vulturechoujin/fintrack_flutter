from fastapi import FastAPI,WebSocket,WebSocketDisconnect
from dotenv import load_dotenv #dotenv is a library for loading environment variables from a .env file, used here to load environment variables for the application
import services.plaid_api as plaid_api
from services.frontend_api import init_frontend,extract_transaction_data
from database.database_operations import getPlaidAccountCursorInDatabaes
import services.frontend_api as frontend_api
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
from algo.date_filter import getThisWeekRange
from datetime import date
# This is a simple Flask application that defines a User class and a single route that returns a test user in JSON format. The application is set to run on all available IP addresses on port 8000, and it includes error handling to return any exceptions as JSON responses.
app = FastAPI()
origins = ["*"]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

plaid_api.plaid_init(app)
init_frontend(app)
if __name__ == '__main__':
    # uvicorn.run(
    #     "main:app",
    #     host="0.0.0.0",
    #     port=8000,
    #     reload=True
    # )
    # print(plaid_api.getPlaidAccountId("access-sandbox-f5fb57b3-3539-4239-96c7-ac2ff6e0fcf0"))
    # print(plaid_api.getPlaidAccountId("access-sandbox-fb8de76b-2eb0-4e64-bbfd-34e148f7481c"))
    # print(plaid_api.getPlaidAccountId("access-sandbox-400ce937-d609-47ce-ac9a-3aeab57efd25"))
    # print(plaid_api.getPlaidAccountId("access-sandbox-fb8de76b-2eb0-4e64-bbfd-34e148f7481c"))
    print(getThisWeekRange(date(2026,6,5)))