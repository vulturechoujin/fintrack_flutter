import json #library for serializing obj to JSON format for writing file
from database.database import supabase

def storeToken(access_token, plaid_account_id="", app_account_id=""):
    TOKEN_FILE = "plaid_token.json"
    with open(TOKEN_FILE, "w") as file:
        json.dump({"access_token": access_token}, file, indent=4)
def storeTokenToDatabase(access_token, plaid_account_id="", app_account_id=""):
    supabase.table("PlaidAccount").upsert({
        "plaidAccountId": plaid_account_id,
        #appAccountId temporarily set to None for testing, will replace later
        "appAccountId": None,
        "plaidAccessTokenEncrypted": access_token  # encrypt this later
    }, on_conflict="plaidAccountId").execute()