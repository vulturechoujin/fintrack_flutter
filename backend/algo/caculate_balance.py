from database.database_operations import updateAccountBalanceInDatabase
def updateBalanceAfterSyncing(plaidAccountChecking,balance,added):
    newBalance = balance
    for transaction in added:
        newBalance+=transaction["amount"]
    updateAccountBalanceInDatabase(plaidAccountChecking,newBalance)
def updateBalanceAfterModifying(plaidAccountChecking,balance,oldTransactionAmount,newTransactionAmount):
    newBalance = balance - oldTransactionAmount + newTransactionAmount
    updateAccountBalanceInDatabase(plaidAccountChecking,newBalance)
    
