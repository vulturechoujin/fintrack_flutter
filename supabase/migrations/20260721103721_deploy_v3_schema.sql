CREATE OR REPLACE FUNCTION upsert_bank_account(
    appaccountid UUID,
    bankname VARCHAR,
    accountnumber VARCHAR,
    balance DECIMAL(12,2),
    lastupdatedAt TIMESTAMP
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO "BankAccount" (
        "appAccountId",
        "bankName",
        "accountNumber",
        "balance",
        "lastUpdatedAt"
    )
    VALUES (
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

ALTER TABLE "Goal"
ADD COLUMN "colorHex" VARCHAR(10);

ALTER TABLE "Notification"
ALTER COLUMN "notificationType" TYPE VARCHAR(50);