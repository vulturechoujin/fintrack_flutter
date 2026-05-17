from flask import Flask,jsonify,Blueprint #flask is a micro web framework for python, jsonify is used to convert python objects to json format
from dotenv import load_dotenv #dotenv is a library for loading environment variables from a .env file, used here to load environment variables for the application
from plaid_api import plaid_init, simulateCreateTransaction,syncPlaidTransaction, getInstitutionsById
# from plaid_api import create_link_token, exchange_public_token, simulateCreateTransaction
# This is a simple Flask application that defines a User class and a single route that returns a test user in JSON format. The application is set to run on all available IP addresses on port 8000, and it includes error handling to return any exceptions as JSON responses.
app = Flask(__name__)
plaid_init(app)
class User:
    def __init__(self, user_id,user_name,phone_number,email,password):
        self.userId = user_id
        self.userName = user_name
        self.phoneNumber = phone_number
        self.userEmail = email
        self.userPassword = password
@app.route('/', methods=['GET'])
def test_get():
    try:
        testUser = User("1","John Doe","1234567890","john.doe@example.com","password")
        return jsonify(testUser.__dict__)
    except Exception as e:
        return jsonify({"error": str(e)})

@app.route('/sync-transaction',methods=['GET'])
def get_transaction():
    try:
        events  = syncPlaidTransaction()
        return events
    except Exception as e:
        return jsonify({"error":str(e)})
if __name__ == '__main__':
    # getToken()
    app.run(host = '0.0.0.0',debug=True,port=8000) #runs the application on all available IP addresses on port 8000, with debug mode enabled for easier troubleshooting during development.
    # simulateCreateTransaction()
