from pypdf import PdfReader
import re
from schema.class_schema import Transaction
from datetime import date
SKIP_LIST = ['NETS QR PURCHASE']
from algo.constant_month_map import MONTH_MAP
import camelot
import traceback
from io import BytesIO 
from algo.regex_extract import extract_date_range,extract_account,extract_date
def is_number(value):
    """Helper function to check if a value is a number"""
    if value is None:
        return False
    try:
        float(value.replace(",", ""))
        return True
    except (ValueError, TypeError):
        return False
def convert_double(value):
    return float(value.replace(",", ""))
def parse_transaction(pdf:BytesIO = None):
    transaction_list  = []
    merchant_description_list = []
    tables = None
    if(pdf != None):
        tables  = camelot.read_pdf(pdf,
                                pages="all",
                                flavor="network",)
    else:
        tables = camelot.read_pdf('utils/OCBC+FRANK+ACCOUNT-8001-Apr-26.pdf',pages="all",flavor = "network")
    openingBalance = None
    closingBalance = None
    current_data_frame  = tables[0].df
    statementStartDate = None
    statementEndDate = None
    account_number = ""
    for data in current_data_frame[6]:
        startDate,endDate = extract_date_range(data)
        if(startDate!=None and endDate != None):
            statementStartDate = startDate
            statementEndDate = endDate
    for data in current_data_frame[0]:
        if("Account" in data):
            account_number = extract_account(data)
    for i in range(0,len(tables),3):
        current_data_frame = tables[i].df
        start_parsing = False
        date = None
        merchant_description_string = ""
        amount = None
        balance_parsing = False
        if(current_data_frame.shape[1]<7):
            break
        for index in range(len(current_data_frame[0])):
            col_0 = current_data_frame[0][index]
            col_6 = current_data_frame[6][index]
            if col_0 == 'Date':
                start_parsing = True
            elif start_parsing:
                # Check if we have a date value (new transaction)
                if col_0:
                    # If we have a previous transaction, create it
                    if date is not None and amount is not None:
                        new_transaction = Transaction()
                        new_transaction.transferDate = extract_date(date,statementStartDate.year)
                        new_transaction.merchantDescription = merchant_description_string.strip()
                        new_transaction.transferAmount = amount
                        transaction_list.append(new_transaction)
                        merchant_description_list.append(merchant_description_string)
                        print(f"Transaction: Date={new_transaction.transferDate}, Merchant={merchant_description_string.strip()}, Amount={amount}")
                        date = None
                        merchant_description_string = ""
                        amount = None
                        # TransactionList.append(new_transaction)
                    # Initialize new transaction
                    date = col_0
                    merchant_description_string = current_data_frame[2][index]
                    withdrawal_col = current_data_frame[4][index]
                    deposit_col = current_data_frame[5][index]
                    
                    # Determine which column contains the amount
                    amount = None
                    if withdrawal_col and is_number(withdrawal_col):
                        amount = -convert_double(withdrawal_col)  # Negative for withdrawal
                    elif deposit_col and is_number(deposit_col):
                        amount = convert_double(deposit_col)   # Positive for deposit
                else:
                    # Continuation of merchant description (blank date)
                    merchant_col = current_data_frame[2][index]
                    if('Total Withdrawals/Deposits' in merchant_col):
                        if date is not None and amount is not None:
                            new_transaction = Transaction()
                            new_transaction.transferDate = extract_date(date,statementStartDate.year)
                            new_transaction.merchantDescription = merchant_description_string.strip()
                            new_transaction.transferAmount = amount
                            transaction_list.append(new_transaction)
                            merchant_description_list.append(merchant_description_string)
                    elif merchant_col:
                        merchant_description_string += "\n" + merchant_col
                    else:
                        pass
            if col_6 == 'Balance':
                balance_parsing = True
            elif balance_parsing:
                if(is_number(col_6) and openingBalance == None):
                    openingBalance = convert_double(col_6)
                elif(is_number(col_6)):
                    closingBalance = convert_double(col_6)
    return {"transaction_list":transaction_list,
            "merchant_description_list":merchant_description_list,
            "account_number":account_number,
            "statement_start_date":statementStartDate,
            "statement_end_date":statementEndDate,
            "opening_balance":openingBalance,
            "closing_balance":closingBalance}