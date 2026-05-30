from fastapi import FastAPI,WebSocket,WebSocketDisconnect
from dotenv import load_dotenv #dotenv is a library for loading environment variables from a .env file, used here to load environment variables for the application
import services.plaid_api as plaid_api
from services.frontend_api import init_frontend,extract_transaction_data
from database.database_operations import getPlaidAccountCursorInDatabaes
import services.frontend_api as frontend_api
import uvicorn
# This is a simple Flask application that defines a User class and a single route that returns a test user in JSON format. The application is set to run on all available IP addresses on port 8000, and it includes error handling to return any exceptions as JSON responses.
app = FastAPI()
plaid_api.plaid_init(app)
init_frontend(app)
if __name__ == '__main__':
    # app.run(host = '0.0.0.0',port=8000) #runs the application on all available IP addresses on port 8000, with debug mode enabled for easier troubleshooting during development.
    # transactionRefresh()
    # print(transactionSync())
    # transaction_data = extract_transaction_data(transactionSync())
    # print(getPlaidAccountId())
    # print(getPlaidAccountCursorInDatabaes(getPlaidAccountId()))
    # frontend_api.getTransaction()
    # plaid_api.sandbox_create_access_token()
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )