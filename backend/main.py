from flask import Flask,jsonify #flask is a micro web framework for python, jsonify is used to convert python objects to json format
from dotenv import load_dotenv #dotenv is a library for loading environment variables from a .env file, used here to load environment variables for the application
import plaid_api
from frontend_api import init_frontend,extract_transaction_data
from database_operations import getPlaidAccountCursorInDatabaes
import frontend_api
from flask_socketio import SocketIO
# This is a simple Flask application that defines a User class and a single route that returns a test user in JSON format. The application is set to run on all available IP addresses on port 8000, and it includes error handling to return any exceptions as JSON responses.
app = Flask(__name__)
socketio = SocketIO(app, cors_allowed_origins="*")
plaid_api.plaid_init(app,socketio)
init_frontend(app,socketio)
if __name__ == '__main__':
    app.run(host = '0.0.0.0',debug=True,port=8000) #runs the application on all available IP addresses on port 8000, with debug mode enabled for easier troubleshooting during development.
    # transactionRefresh()
    # print(transactionSync())
    # transaction_data = extract_transaction_data(transactionSync())
    # print(getPlaidAccountId())
    # print(getPlaidAccountCursorInDatabaes(getPlaidAccountId()))
    # frontend_api.getTransaction()
    # plaid_api.sandbox_create_access_token()
