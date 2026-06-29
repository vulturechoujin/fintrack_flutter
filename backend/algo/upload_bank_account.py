# existing = (
#     supabase.table("BankAccount")
#     .select("balance")
#     .eq("appAccountId", app_account_id)
#     .eq("accountNumber", account_number)
#     .maybe_single()
#     .execute()
# )

# balance = max(existing.data["balance"], new_balance) if existing.data else new_balance

# supabase.table("BankAccount").upsert(
#     {
#         "bankAccountId": bank_account_id,
#         "appAccountId": app_account_id,
#         "accountNumber": account_number,
#         "balance": balance,
#     },
#     on_conflict="appAccountId,accountNumber",
# ).execute()