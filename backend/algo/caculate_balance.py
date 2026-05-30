from database.database_operations import updateAccountBalanceInDatabase
from schema.class_schema import Transaction
def updateBalanceAfterSyncing(plaidAccountChecking,balance,added:Transaction):
    newBalance = balance
    for transaction in added:
        newBalance-=transaction.transferAmount
    updateAccountBalanceInDatabase(plaidAccountChecking,newBalance)
    return newBalance
def updateBalanceAfterModifying(plaidAccountChecking,balance,oldTransactionAmount,newTransactionAmount):
    newBalance = balance + oldTransactionAmount - newTransactionAmount
    updateAccountBalanceInDatabase(plaidAccountChecking,newBalance)