import pandas as pd
import schema.class_schema as schema
from utils.categorize_dataset import categorize
from database.database import supabase
from datetime import date
import uuid
import traceback
#upload transaction and bank account information to the database. It takes a dictionary containing transaction data, merchant descriptions, account number, statement dates, opening and closing balances, along with the app account ID and file name. The function categorizes the merchant descriptions, generates a unique bank account ID, and inserts or updates the relevant records in the 'BankAccount', 'Statement', and 'Transaction' tables in the Supabase database.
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
    try:
        get_bank_account = (supabase.table("BankAccount")
                        .select("bankAccountId")
                        .eq("appAccountId",app_account_id)
                        .eq("bankName","OCBC").execute()).data
        if(len(get_bank_account)==0):
            bank_account_id = str(uuid.uuid4())
        else:
            bank_account_id = get_bank_account[0]['bankAccountId']
        (supabase.rpc("upsert_bank_account",{"appaccountid":app_account_id,
                                            "bankaccountid":bank_account_id,
                                            "bankname":'OCBC',
                                            'accountnumber':account_number,
                                            "balance":closing_balance,
                                            "lastupdatedat":statement_start_date.isoformat()})
                                            .execute())
        supabase.table('Statement').upsert({
            "bankAccountId": bank_account_id,
            "statementStartDate": statement_start_date.isoformat(),
            "statementEndDate": statement_end_date.isoformat(),
            "openingBalance": opening_balance,
            "closingBalance": closing_balance,
            "fileName": file_name
        }).execute()

        # for idx in range(len(transaction_list)):
        #     transaction_list[idx].merchantDescription = merchant_df.iloc[idx]['merchant_description']
        #     transaction_list[idx].category = merchant_df.iloc[idx]['category']
        #     if(transaction_list[idx].transferAmount>0):
        #         transaction_list[idx].category = 'Income'
        #     supabase.table('Transaction').upsert({
        #         "appAccountId": app_account_id,
        #         "bankAccountId": bank_account_id,
        #         "transferAmount": transaction_list[idx].transferAmount,
        #         "currency": transaction_list[idx].currency,
        #         "transferDate": transaction_list[idx].transferDate.isoformat(),
        #         "merchantDescription": transaction_list[idx].merchantDescription,
        #         "category": transaction_list[idx].category,
        #     }).execute()
    except Exception:
        traceback.print_exc()