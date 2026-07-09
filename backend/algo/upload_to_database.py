import pandas as pd
import schema.class_schema as schema
from utils.categorize_dataset import categorize
from database.database import supabase
from datetime import date
import uuid
def upload_transaction_and_bank_to_dabase(data:dict[str,list],app_account_id,file_name:str):
    transaction_list:list[schema.Transaction] = data['transaction_list']
    merchant_description_list:list = data['merchant_description_list']
    account_number:str  = data['account_number']
    statement_start_date:date = data['statement_start_date']
    statement_end_date:date = data['statement_end_date']
    merchant_df = pd.DataFrame({'merchant_description':merchant_description_list})
    opening_balance =data['opening_balance']
    closing_balance = data['closing_balance']
    merchant_df = categorize(merchant_df)
    bank_account_id = str(uuid.uuid4())
    supabase.table('BankAccount').upsert({
        "bankAccountId": bank_account_id,
        "appAccountId": app_account_id,
        "accountNumber": account_number,
        "balance": closing_balance,
        "lastUpdatedAt":statement_end_date,
    }).execute()
    supabase.table('Statement').upsert({
        "bankAccountId": bank_account_id,
        "statementStartDate": statement_start_date.isoformat(),
        "statementEndDate": statement_end_date.isoformat(),
        "openingBalance": opening_balance,
        "closingBalance": closing_balance,
        "fileName": file_name
    }).execute()

    for idx in range(len(transaction_list)):
        transaction_list[idx].merchantDescription = merchant_df.iloc[idx]['merchant_description']
        transaction_list[idx].category = merchant_df.iloc[idx]['category']
        if(transaction_list[idx].transferAmount>0):
            transaction_list[idx].category = 'Income'
        supabase.table('Transaction').upsert({
            "appAccountId": app_account_id,
            "bankAccountId": bank_account_id,
            "transferAmount": transaction_list[idx].transferAmount,
            "currency": transaction_list[idx].currency,
            "transferDate": transaction_list[idx].transferDate.isoformat(),
            "merchantDescription": transaction_list[idx].merchantDescription,
            "category": transaction_list[idx].category,
        }).execute()

