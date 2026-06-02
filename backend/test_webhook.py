#Transaction refresh must be later integrated in frontend so that we can show it to the team manager.
from services.plaid_api import transactionRefresh, fireItemWebhook
transactionRefresh("access-sandbox-5926d5fb-fb9f-4b49-8115-32f1fdaa097a")