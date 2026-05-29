#Transaction class is used between frontend and backend, stored in database. To get it, use transactionSync()
class Transaction:
    def __init__(self,transactionId,plaidTransactionId,plaidAccountChecking,appAccountId,transferAmount,currency,date,transferType):
        self.transactionId = transactionId
        self.plaidTransactionId = plaidTransactionId
        self.plaidAccountChecking = plaidAccountChecking
        self.appAccountId = appAccountId
        self.transferAmount = transferAmount
        self.currency = currency
        self.transferDate = date
        self.transferType = transferType
#PlaidAccount, must be stored securely in database or somewhere else
class PlaidAccount:
    def __init__(self,plaidAccountId,plaidAccountChecking,appAccountId,plaidAccessTokenEncrypted,balance):
        self.plaidAccountId = plaidAccountId
        self.plaidAccountChecking = plaidAccountChecking
        self.appAccountId = appAccountId
        self.plaidAccessTokenEncrypted = plaidAccessTokenEncrypted
        self.balance = balance