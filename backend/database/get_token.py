import json
#get Token stored in json for testing.
def getToken():
    #get access token after choosing institution in front end
    try:
        TOKEN_FILE = "plaid_token.json"

        with open(TOKEN_FILE, "r") as file:
            data = json.load(file)
        access_token = data["access_token"]
        return access_token
    except Exception:
        return ""
