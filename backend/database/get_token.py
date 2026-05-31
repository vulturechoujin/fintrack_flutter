from database.database_operations import getAccessTokenInDatabase
#get Token stored in json for testing.
def getToken():
    return getAccessTokenInDatabase()