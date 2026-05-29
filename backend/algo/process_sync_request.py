from plaid_api import getPlaidAccountId,transactionSync
from extract_transaction_data import extract_transaction_data
from database_operations import getAppAccountIdWithPlaidAccountChecking, getAccountBalanceFromDatabase
from caculate_balance import updateBalanceAfterSyncing
from database import supabase
def process_sync_request():
    # get user id
    plaid_account_checking_id = getPlaidAccountId()
    added = transactionSync(plaid_account_checking_id)
    app_account_id = getAppAccountIdWithPlaidAccountChecking(plaid_account_checking_id)
    added = extract_transaction_data(added, app_account_id)
    addedInJson = []
    for obj in added:
        objDictCopy = obj.__dict__.copy()
        objDictCopy.pop("transactionId", None)
        if objDictCopy.get("transferDate"):
            objDictCopy["transferDate"] = objDictCopy["transferDate"].isoformat()
        supabase.table("Transaction").upsert(objDictCopy, on_conflict="transactionId",ignore_duplicates=True).execute()
    balance = getAccountBalanceFromDatabase(plaid_account_checking_id)
    updateBalanceAfterSyncing(app_account_id,balance)
