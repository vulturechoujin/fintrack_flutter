class Transaction:
    def __init__(self,transactionId,plaidAccountId,appAccountId,transferAmount,currency,date,transferType):
        self.transactionId = transactionId
        self.plaidAccountId = plaidAccountId
        self.appAccountId = appAccountId
        self.transferAmount = transferAmount
        self.currency = currency
        self.transferDate = date
        self.transferType = transferType
class PlaidAccount:
    def __init__(self,plaidAccountId,appAccountId,plaidAccessTokenEncrypted,balance):
        self.plaidAccountId = plaidAccountId
        self.appAccountId = appAccountId
        self.plaidAccessTokenEncrypted = plaidAccessTokenEncrypted
        self.balance = balance
