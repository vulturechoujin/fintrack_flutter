from fastapi import Request
#plaid API lib
import plaid
#PLAID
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
from plaid.model.institutions_get_by_id_request import InstitutionsGetByIdRequest
from plaid.model.item_get_request import ItemGetRequest
from plaid.model.transactions_refresh_request import TransactionsRefreshRequest
from plaid.model.transactions_sync_request import TransactionsSyncRequest
from plaid.model.sandbox_public_token_create_request_options import SandboxPublicTokenCreateRequestOptions
from plaid.model.sandbox_public_token_create_request import SandboxPublicTokenCreateRequest
from plaid.model.account_subtype import AccountSubtype
from plaid.model.sandbox_item_fire_webhook_request import SandboxItemFireWebhookRequest
from plaid.model.webhook_type import WebhookType
from plaid.model.sandbox_transactions_create_request import SandboxTransactionsCreateRequest
import random
#Necessary server libs
import os #os is a library for interacting with the operating system, used here to access environment variables
import dotenv #dotenv is a library for loading environment variables from a .env file, used here to load environment variables for the application
import certifi
import json
from schema.class_schema import PlaidAccount, TRANSACTION_DESCRIPTIONS
from database.database_operations import getPlaidAccountCursorInDatabaes, updatePlaidAccountCursorInDatabase
from datetime import date
from config import WEBHOOK_URL
#Get environment file
environment_file = dotenv.find_dotenv()
dotenv.load_dotenv(environment_file)
#Intializing plaid connection
client_id = os.getenv('CLIENT_ID')
secret = os.getenv('SECRET')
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
#Prevent certificatio error
os.environ["SSL_CERT_FILE"] = certifi.where()


#interacting with frontend and create a Plaid link token (may not be used)
def plaid_init(app):
    @app.get('/create_link_token')
    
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
        print(response)
        link_token = response['link_token']
        return ({
            "link_token": link_token
        })
    #exchange public token route with frontend
    @app.post('/exchange_public_token')
    def exchange_public_token(request:Request):
        try:
            data = request.get_json()

            public_token = data["public_token"]

            exchange_request = ItemPublicTokenExchangeRequest(
                public_token=public_token
            )

            response = client.item_public_token_exchange(exchange_request)
            access_token = response["access_token"]
            return ({
                "message": "Bank linked successfully",
                "access_token": access_token
            })
        except Exception as e:
            return ({
                "error": str(e)
            })
#Auto creating the necessary access_token for testing
def sandbox_create_access_token():
    pt_request = SandboxPublicTokenCreateRequest(
    institution_id="ins_109508",
    initial_products=[Products('transactions')],
    options = SandboxPublicTokenCreateRequestOptions(
        override_username = 'user_transactions_dynamic',
        override_password = 'a',
        webhook = WEBHOOK_URL)
    )
    pt_response = client.sandbox_public_token_create(pt_request)
    # The generated public_token can now be
    # exchanged for an access_token
    exchange_request = ItemPublicTokenExchangeRequest(
        public_token=pt_response['public_token']
    )
    exchange_response = client.item_public_token_exchange(exchange_request)
    access_token = exchange_response['access_token']
    item_id = getPlaidItem(access_token)['item_id']
    return {
        "access_token": access_token,
        "item_id": item_id
    }

#creating new transaction
def transactionRefresh(access_token):
    request = TransactionsRefreshRequest(access_token=access_token)
    response = client.transactions_refresh(request)
    return response

#sync new transaction (will be modified to work with database)
def transactionSync(access_token,plaidAccountChecking):
    cursor = getPlaidAccountCursorInDatabaes(plaidAccountChecking)
    added = []
    modified = []
    removed = [] 
    has_more = True
    # Iterate through each page of new transaction updates for item
    while has_more:
        request = TransactionsSyncRequest(
            access_token=access_token,
            cursor=cursor,
        )
        response = client.transactions_sync(request)
        added.extend(response['added'])
        modified.extend(response['modified'])
        removed.extend(response['removed'])
        has_more = response['has_more']
        cursor = response['next_cursor']
    updatePlaidAccountCursorInDatabase(cursor,plaidAccountChecking)
    return added

#get checking account id
def getPlaidCheckingAccountId(accounts):
    for account in accounts:
        if(account.subtype == AccountSubtype("checking")):
            return account["account_id"]
    return ""
#get specific account id of the sandbox environment
def getPlaidAccountId(access_token):
    request = AccountsGetRequest(access_token)
    response = client.accounts_get(request)
    accounts = response['accounts']
    return getPlaidCheckingAccountId(accounts)

#Get instituion name
def getInstitionId(access_token): 
    request = ItemGetRequest(
    access_token=access_token
    )

    response = client.item_get(request)
    # print(response)
    return response["item"]["institution_id"]

def getInstitutionsNameById():
    insitution_id = getInstitionId()
    request = InstitutionsGetByIdRequest(
        institution_id=insitution_id,
        country_codes=[CountryCode('US')]
    )
    response = client.institutions_get_by_id(request)
    return response["institution"]["name"]

#Use this function for database implementation method
#For now, access token will be stored without encryption or hashing
def getPlaidAccountInformationInClass(plaid_access_token):
    plaid_account_id = getPlaidAccountId(plaid_access_token)
    return PlaidAccount("",plaid_account_id,
                        "default",plaid_access_token, None)

#Item
def getPlaidItem(access_token):
    request = ItemGetRequest(access_token=access_token)
    response = client.item_get(request)
    item = response['item']
    print(item)
    return item

#Webhook
def fireItemWebhook(access_token):
    request = SandboxItemFireWebhookRequest(
    access_token=access_token,
    webhook_type= WebhookType("TRANSACTIONS"),
    webhook_code="SYNC_UPDATES_AVAILABLE"
    )
    response = client.sandbox_item_fire_webhook(request)
    print(response)
#Transfer Request
#simulating transaction process with sandbox environment
def simulateCreateTransaction(access_token):
    request = SandboxTransactionsCreateRequest(
        access_token=access_token,
        transactions=[
            {
                "amount": 1.00,
                "date_transacted": date.today(),
                "date_posted": date.today(),
                "description": random.choice(TRANSACTION_DESCRIPTIONS)
            }
        ]
    )
    response = client.sandbox_transactions_create(request)
    return response