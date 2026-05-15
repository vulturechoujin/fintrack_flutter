#plaid API lib
import plaid
from plaid.api import plaid_api
from plaid.model.link_token_create_request import LinkTokenCreateRequest
from plaid.model.link_token_create_request_user import LinkTokenCreateRequestUser
from plaid.model.products import Products
from plaid.model.country_code import CountryCode
from plaid.model.item_public_token_exchange_request import ItemPublicTokenExchangeRequest
from plaid.model.transfer_create_request import TransferCreateRequest
from plaid.model.transfer_authorization_create_request import TransferAuthorizationCreateRequest
from plaid.model.transfer_type import TransferType
from plaid.model.transfer_ach_network import TransferACHNetwork
from plaid.model.transfer_network  import TransferNetwork
from plaid.model.ach_class import ACHClass
from plaid.model.transfer_authorization_user_in_request import TransferAuthorizationUserInRequest
from plaid.model.accounts_get_request import AccountsGetRequest
from plaid.model.transfer_event_sync_request import TransferEventSyncRequest
from plaid.model.sandbox_transfer_simulate_request import SandboxTransferSimulateRequest
from flask import Flask,jsonify,request #flask is a micro web framework for python, jsonify is used to convert python objects to json format
import os #os is a library for interacting with the operating system, used here to access environment variables
from dotenv import load_dotenv #dotenv is a library for loading environment variables from a .env file, used here to load environment variables for the application
import requests
import json
from backend.store_token import storeToken
def getToken():
    #get access token after choosing institution in front end
    try:
        TOKEN_FILE = "plaid_token.json"

        with open(TOKEN_FILE, "r") as file:
            data = json.load(file)
        access_token = data["access_token"]
        return access_token
    except Exception:
        return ""

app = Flask(__name__)
load_dotenv()
#config to connect to sandbox environment of plaid
configuration = plaid.Configuration(
    host=plaid.Environment.Sandbox,
    api_key={
        'clientId': client_id,
        'secret': secret,
    }
)

api_client = plaid.ApiClient(configuration) 
client = plaid_api.PlaidApi(api_client)
#interacting with frontend and create a Plaid link token 
@app.route('/create_link_token', methods=['GET'])
def create_link_token():
    request = LinkTokenCreateRequest(
        products=[Products('auth'), Products('transactions')],
        client_name="Plaid Test App",
        country_codes=[CountryCode('US')],
        language='en',
        webhook='https://sample-web-hook.com',
        link_customization_name='default',
        android_package_name='cdn.plaid.test',
        user=LinkTokenCreateRequestUser(
            client_user_id='123-test-user-id'
        )
    )
    # create link token
    response = client.link_token_create(request) #response of requesting link token creation
    link_token = response['link_token']
    print(link_token)
    return jsonify({
        "link_token": link_token
     })
#exchange public token route with frontend
@app.route('/exchange_public_token', methods=['POST'])
def exchange_public_token():
    access_token = getToken()
    try:
        if access_token == "":
            data = request.get_json()

            public_token = data["public_token"]

            exchange_request = ItemPublicTokenExchangeRequest(
                public_token=public_token
            )

            response = client.item_public_token_exchange(exchange_request)
            access_token = response["access_token"]
            storeToken(access_token)
            syncPlaidTransaction()
            return jsonify({
                "message": "Bank linked successfully",
                "access_token": access_token
            })
            
    except Exception as e:
        return jsonify({
            "error": str(e)
        })
#sync plaid transaction
def syncPlaidTransaction():
    request = TransferEventSyncRequest(
        after_id=4,
        count=22
    )
    response = client.transfer_event_sync(request)
    events = response["transfer_events"]
    for event in events:
        print(event)
  # iterate through events
#get specific account id of the sandbox environment
def getAcocuntId():
    request = AccountsGetRequest(access_token=getToken())
    response = client.accounts_get(request)
    accounts = response['accounts']
    return accounts[0]["account_id"]
#generate transfer authorization
def generateTransferAuthorization():
    account_id = getAcocuntId()
    access_token = getToken()
    request = TransferAuthorizationCreateRequest(
    access_token=access_token,
    account_id=account_id,
    type=TransferType('debit'),
    network=TransferNetwork('ach'),
    amount='5.00',
    user=TransferAuthorizationUserInRequest(legal_name='Anne Charleston'),
    ach_class=ACHClass('ppd')
)
    response = client.transfer_authorization_create(request)
    return response['authorization']['id']
#creating a transfer request
def transferCreateRequest():
    authorization_id = generateTransferAuthorization()
    access_token = getToken()
    account_id = getAcocuntId()
    request = TransferCreateRequest(
    access_token=access_token,
    account_id=account_id,
    authorization_id=authorization_id,
    description='payment',
)
    response = client.transfer_create(request)
    return response['transfer']['id']
#simulating transaction process with sandbox environment
def simulateCreateTransaction():
    transfer_id = transferCreateRequest()
    request = SandboxTransferSimulateRequest(
        transfer_id=transfer_id,
        event_type='posted'
    )
    response = client.sandbox_transfer_simulate(request)
    print(response)
