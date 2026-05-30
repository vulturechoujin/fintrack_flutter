from services.plaid_api import getPlaidAccountId,transactionSync
from algo.extract_transaction_data import extract_transaction_data
from database.database_operations import getAccountBalanceFromDatabase
from algo.caculate_balance import updateBalanceAfterSyncing
from database.database import supabase
def process_sync_request():
    # get user id
    plaid_account_checking_id = getPlaidAccountId()
    added = transactionSync(plaid_account_checking_id)
    added = extract_transaction_data(added)
    addedInJson = []
    # for obj in added:
    #     objDictCopy = obj.__dict__.copy()
    #     objDictCopy.pop("transactionId", None)
    #     if objDictCopy.get("transferDate"):
    #         objDictCopy["transferDate"] = objDictCopy["transferDate"].isoformat()
    #     supabase.table("Transaction").upsert(objDictCopy, on_conflict="transactionId",ignore_duplicates=True).execute()
    # balance = getAccountBalanceFromDatabase(plaid_account_checking_id)
    # updateBalanceAfterSyncing(plaid_account_checking_id,balance)
