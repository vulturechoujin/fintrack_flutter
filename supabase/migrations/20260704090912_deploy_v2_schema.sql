CREATE OR REPLACE FUNCTION upsert_bank_account(
    bankaccountid UUID,
    appaccountid UUID,
    accountnumber VARCHAR,
    balance DECIMAL(12,2),
    lastupdatedAt TIMESTAMP
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO "BankAccount" (
        "bankAccountId",
        "appAccountId",
        "accountNumber",
        "balance",
        "lastUpdatedAt"
    )
    VALUES (
        bankaccountid,
        appaccountid,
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

