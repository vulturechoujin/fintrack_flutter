#Transaction refresh must be later integrated in frontend so that we can show it to the team manager.
from services.plaid_api import simulateCreateTransaction, fireItemWebhook
simulateCreateTransaction("access-sandbox-5c0d29f0-66c5-4bca-baa8-acc5ea579e40")
fireItemWebhook("access-sandbox-5c0d29f0-66c5-4bca-baa8-acc5ea579e40")