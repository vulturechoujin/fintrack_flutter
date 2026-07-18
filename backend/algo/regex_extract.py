import re
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.naive_bayes import MultinomialNB
from sklearn.model_selection import train_test_split
from datetime import date
from algo.constant_month_map import MONTH_MAP
#list of common payment methods
PAYMENT_METHOD = [
    "fast payment",
    "fund transfer",
    "nets qr",
    "debit purchase",
    "giro coll",
    "paynow mobile",
    "qr code",
    "paynow"
]
#list of unnecessary words to remove from transaction description
UNNECESSARY_WORD_LIST = [
    "ref",
    "from",
    "to",
    "purchase",
    "of",
    "payment",
    "pay",
    "via",
    "for",
    "at",
    "the",
    "by",
    "transfer",
    "txn",
    "transaction",
    "balance",
    "xx",
    "dbss",
]
#list of common city and university names to remove from transaction description
CITY_UNI_LIST = [
    "nus",
    "national university",
    "sg",
    "singapore",
    "changi",
    "ocbc",
    "frank",
]
#list of words to remove from transaction description
REMOVE_WORDS = (
    PAYMENT_METHOD +
    UNNECESSARY_WORD_LIST +
    CITY_UNI_LIST
)
REMOVE_WORDS.sort(key=len, reverse=True)
REMOVE_WORD_REGEX = re.compile(
    r"\b(?:{})\b".format(
        "|".join(map(re.escape, REMOVE_WORDS))
    ),
    flags=re.IGNORECASE,
)

#clean transaction description
def remove_punctuation(df):
    df['merchant_description'] = df['merchant_description'].str.replace(r'[^\w\s]', ' ', regex= True)
def remove_numbers(df):
    df['merchant_description'] = df['merchant_description'].str.replace(r'\d+', ' ', regex= True)
def collapse_multiple_spaces(df):
    df['merchant_description'] = df['merchant_description'].str.replace(r'\s+', ' ', regex= True)
def remove_domain(df):
    df['merchant_description'] = df['merchant_description'].str.replace(r'/http:\/\/(?:www\.)?([a-z0-9\-]+)(?:\.[a-z\.]+[\/]?).*/i','',regex=True)
def remove_newline(df):
    df['merchant_description'] = df['merchant_description'].str.replace(r'[\r\n]+',' ',regex=True)
def convert_to_lowercase(df):
    df['merchant_description'] = df['merchant_description'].str.lower()
def remove_unncessary_word(df):
    #remove one character word: 'a','b''c','C'...
    df['merchant_description'] = df['merchant_description'].str.replace(REMOVE_WORD_REGEX, '', regex=True)
def remove_one_character(df):
    df['merchant_description'] = df['merchant_description'].str.replace(r'\b[A-Za-z]\b','',regex=True)
def remove_trailing_space(df):
    df['merchant_description'] = df['merchant_description'].str.strip()

#cleaned the transaction description in the dataframe by applying a series of text preprocessing functions to remove punctuation, numbers, unnecessary words, and other unwanted characters, while also converting the text to lowercase and collapsing multiple spaces.
def cleaned_dataframe(df):
    convert_to_lowercase(df)
    remove_punctuation(df)
    remove_newline(df)
    remove_domain(df)
    remove_numbers(df)
    remove_unncessary_word(df)
    remove_one_character(df)
    collapse_multiple_spaces(df)
    remove_trailing_space(df)
#extract data after pdf parsing
def extract_date_range(date_string):
    statementStartDate = None
    statementEndDate = None
    for m in re.finditer(r"(\d|\d{2})\s+(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)\s+(\d{4})\s+TO\s+(\d|\d{2})\s+(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)\s+(\d{4})",date_string):
        startDate =int(m.group(1))
        startMonth = MONTH_MAP[m.group(2)]
        startYear = int(m.group(3))
        endDate = int(m.group(4))
        endMonth = MONTH_MAP[m.group(5)]
        endYear = int(m.group(6))
        statementStartDate = date(startYear,startMonth,startDate)
        statementEndDate = date(endYear,endMonth,endDate)
    if(statementStartDate==None):
        return None,None
    return statementStartDate,statementEndDate
#extract date from PDF date string, given a specific year. It uses regular expressions 
#to find patterns in the date string that match a day and month format, and then constructs a date object using the provided year. If no valid date is found, it returns None.
def extract_date(date_string,date_year:int):
    result_date = None
    date_string = date_string.strip()
    for m in re.finditer(r"(\d|\d{2})\s+(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)",date_string):
        startDate =int(m.group(1))
        startMonth = MONTH_MAP[m.group(2)]
        result_date = date(date_year,startMonth,startDate)        
    if(result_date==None):
        return None
    return result_date

#extract account number from a string using regular expressions. It searches for sequences of digits in the input string and returns the last matched sequence as the account number. If no digits are found, it returns an empty string.
def extract_account(account_string):
    account:str = ""
    for m in re.finditer(r"(\d+)",account_string):
        account = m.group(0)
    return account
