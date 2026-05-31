from database.database_operations import getAccessTokenInDatabase
#get Token stored in json for testing.
def getToken(app_account_id):
    return getAccessTokenInDatabase(app_account_id)