from services.plaid_api import getPlaidAccountId,transactionSync
from algo.extract_transaction_data import extract_transaction_data
from database.database_operations import getAccountBalanceFromDatabase
from algo.caculate_balance import updateBalanceAfterSyncing
from database.database import supabase
from schema.class_schema import Transaction
def process_sync_request(access_token):
    plaid_account_checking_id = getPlaidAccountId(access_token)
    added = transactionSync(access_token,plaid_account_checking_id)
    added:Transaction = extract_transaction_data(access_token,added)
    for obj in added:
        objDictCopy = obj.__dict__.copy()
        objDictCopy.pop("transactionId", None)
        if objDictCopy.get("transferDate"):
            objDictCopy["transferDate"] = objDictCopy["transferDate"].isoformat()
        supabase.table("Transaction").upsert(objDictCopy, on_conflict="transactionId",ignore_duplicates=True).execute()
    balance = getAccountBalanceFromDatabase(plaid_account_checking_id)
    balance = updateBalanceAfterSyncing(plaid_account_checking_id,balance,added)
    return balance
