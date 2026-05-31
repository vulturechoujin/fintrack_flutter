#Transaction refresh must be later integrated in frontend so that we can show it to the team manager.
from services.plaid_api import transactionRefresh, fireItemWebhook
transactionRefresh("access-sandbox-8d3ed985-01b4-45b1-8894-2cc161dff290")