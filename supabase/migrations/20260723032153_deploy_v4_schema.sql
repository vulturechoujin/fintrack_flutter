CREATE OR REPLACE FUNCTION upsert_bank_account(
    bankaccountid UUID,
    appaccountid UUID,
    bankname VARCHAR,
    accountnumber VARCHAR,
    balance DECIMAL(12,2),
    lastupdatedat TIMESTAMP
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO "BankAccount" (
        "bankAccountId",
        "appAccountId",
        "bankName",
        "accountNumber",
        "balance",
        "lastUpdatedAt"
    )
    VALUES (
        bankaccountid,
        appaccountid,
        bankname,
        accountnumber,
        balance,
        lastUpdatedAt
    )
    ON CONFLICT ("appAccountId", "accountNumber")
    DO UPDATE
    SET
        "balance" = EXCLUDED."balance",
        "lastUpdatedAt" = EXCLUDED."lastUpdatedAt"
    WHERE
        EXCLUDED."lastUpdatedAt" > "BankAccount"."lastUpdatedAt";
END;
$$;
