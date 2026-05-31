from services.plaid_api import getPlaidAccountId
from schema.class_schema import Transaction
#extract important data after transactionSync() request to store in database.
def extract_transaction_data(access_token,transactions):
    checking_account_transaction = []
    checking_account_id = getPlaidAccountId(access_token)
    for transaction in transactions:
        if(transaction['account_id'] == checking_account_id):
            formattedTransaction = Transaction(
                "",
                transaction['transaction_id'],
                transaction['account_id'],
                transaction['amount'],
                transaction['iso_currency_code'],
                transaction['authorized_date'],
                transaction['personal_finance_category']['primary'],
            )
            checking_account_transaction.append(formattedTransaction)
    return checking_account_transaction
