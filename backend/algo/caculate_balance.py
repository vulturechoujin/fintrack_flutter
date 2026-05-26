from database_operations import updateAccountBalanceInDatabase
def updateBalanceAfterSyncing(plaidAccountId,balance,added):
    newBalance = balance
    for transaction in added:
        newBalance+=transaction["amount"]
    updateAccountBalanceInDatabase(plaidAccountId,newBalance)
def updateBalanceAfterModifying(plaidAccountId,balance,oldTransactionAmount,newTransactionAmount):
    newBalance = balance - oldTransactionAmount + newTransactionAmount
    updateAccountBalanceInDatabase(plaidAccountId,newBalance)
    
