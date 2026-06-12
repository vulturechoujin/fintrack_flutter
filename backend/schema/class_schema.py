TRANSACTION_DESCRIPTIONS = (
    "Coffee Shop",
    "Lunch",
    "Supermarket",
    "Salary Deposit",
    "Netflix",
    "Electric Bill",
    "Grab",
    "Uber",
    "Gas Station",
    "Movie Ticket",
    "Gym Membership",
)
#Transaction class is used between frontend and backend, stored in database. To get it, use transactionSync()
class Transaction:
    def __init__(self,transactionId,plaidTransactionId,plaidAccountChecking,transferAmount,currency,date,transferType,merchantName,createdAt):
        self.transactionId = transactionId
        self.plaidTransactionId = plaidTransactionId
        self.plaidAccountChecking = plaidAccountChecking
        self.transferAmount = transferAmount
        self.currency = currency
        self.transferDate = date
        self.transferType = transferType
        self.merchantName = merchantName
        self.createdAt = createdAt
#PlaidAccount, must be stored securely in database or somewhere else
class PlaidAccount:
    def __init__(self,plaidAccountId,plaidAccountChecking,appAccountId,plaidAccessTokenEncrypted,plaidItemId,balance):
        self.plaidAccountId = plaidAccountId
        self.plaidAccountChecking = plaidAccountChecking
        self.appAccountId = appAccountId
        self.plaidAccessTokenEncrypted = plaidAccessTokenEncrypted
        self.plaidItemId = plaidItemId
        self.balance = balance

#Notification class is used to track user notifications
class Notification:
    def __init__(self,notificationId,appAccountId,notificationType,notificationTitle,notificationMessage,notificationIsRead,notificationCreatedAt):
        self.notificationId = notificationId
        self.appAccountId = appAccountId
        self.notificationType = notificationType
        self.notificationTitle = notificationTitle
        self.notificationMessage = notificationMessage
        self.notificationIsRead = notificationIsRead
        self.notificationCreatedAt = notificationCreatedAt

#Goal class is used to track user savings goals
class Goal:
    def __init__(self,goalId,appAccountId,targetAmount,currentAmount,targetDate,levelImportance,createdAt):
        self.goalId = goalId
        self.appAccountId = appAccountId
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.targetDate = targetDate
        self.levelImportance = levelImportance #1 is the lowest,2 is medium,3 is highest level, 4 is critical need to solved immediately
        self.createdAt = createdAt

class AppAccount:
    def __init__(self,appAccountId,displayName,googleAccountId,profilePicture,createdAt,linkedAt):
        self.appAccountId = appAccountId
        self.displayName = displayName
        self.googleAccountId = googleAccountId
        self.profilePicture = profilePicture
        self.createdAt = createdAt
        self.linkedAt = linkedAt    

class CategorySummary:
    def __init__(
        self,
        plaidAccountChecking=None,
        transferType="",
        totalTransferAmount=""
    ):
        self.plaidAccountChecking = plaidAccountChecking
        self.transferType = transferType
        self.totalTransferAmount = totalTransferAmount
