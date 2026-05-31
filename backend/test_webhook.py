#Transaction refresh must be later integrated in frontend so that we can show it to the team manager.
from services.plaid_api import transactionRefresh, fireItemWebhook
transactionRefresh("access-sandbox-a445795b-ae6d-4992-a09c-233272ec4eb2")