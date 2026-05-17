import json #library for serializing obj to JSON format for writing file
def storeToken(access_token):
    TOKEN_FILE = "plaid_token.json"
    data = {
        "access_token": access_token
    }
    with open(TOKEN_FILE, "w") as file: #auto create file if no existence
        json.dump(data, file, indent=4)
    print("Access token saved.")