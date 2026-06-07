#Transaction refresh must be later integrated in frontend so that we can show it to the team manager.
from services.plaid_api import simulateCreateTransaction,fireItemWebhook
simulateCreateTransaction("access-sandbox-04b7382f-551b-4c03-abc6-5cf98ebacf1b")
fireItemWebhook("access-sandbox-04b7382f-551b-4c03-abc6-5cf98ebacf1b")