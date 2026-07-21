-- Create Notification table
    CREATE TABLE IF NOT EXISTS "Notification" (
        "notificationId" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        "appAccountId" UUID NOT NULL,
        "notificationType" UUID NOT NULL,
        "notificationTitle" VARCHAR(120) NOT NULL,
        "notificationMessage" TEXT NOT NULL,
        "notificationIsRead" BOOLEAN DEFAULT TRUE,
        "notificationCreatedAt" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_notification_account FOREIGN KEY ("appAccountId") REFERENCES "AppAccount"("appAccountId") ON DELETE CASCADE
    );

-- Create Goal table
CREATE TABLE IF NOT EXISTS "Goal" (
    "goalId" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "appAccountId" UUID NOT NULL,
    "goalName" VARCHAR(120) NOT NULL,
    "targetAmount" DECIMAL(12,2) NOT NULL,
    "currentAmount" DECIMAL(12,2) DEFAULT 0,
    "targetDate" DATE NOT NULL,
    "levelImportance" INTEGER DEFAULT 1,
    "goalCreatedAt" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_goal_account FOREIGN KEY ("appAccountId") REFERENCES "AppAccount"("appAccountId") ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS "Insight" (
    "insightId" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "appAccountId" UUID NOT NULL REFERENCES "AppAccount"("appAccountId") ON DELETE CASCADE,
    "insightContent" TEXT NOT NULL,
    "insightCreatedAt" TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_insight_app_account_id
ON "Insight" ("appAccountId");
CREATE INDEX idx_insight_created_at
ON "Insight" ("insightCreatedAt" DESC);

-- Create indexes for better query performance
CREATE INDEX idx_notification_appAccountId ON "Notification"("appAccountId");
CREATE INDEX idx_notification_created_at
ON "Notification"("notificationCreatedAt" DESC);
CREATE INDEX idx_goal_appAccountId ON "Goal"("appAccountId");
-- Create a function to update balance when upserting bank account records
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

ALTER TABLE "BankAccount"
RENAME COLUMN "accountName" TO "bankName";

ALTER TABLE "BankAccount"
ADD CONSTRAINT bank_name_check
CHECK ("bankName" IN ('OCBC', 'MANUAL'));


-- Group transactions by account and category on a monthly basis
CREATE OR REPLACE FUNCTION transaction_total_by_account_monthly(
    app_account_id UUID,
    select_year INT,
    select_month INT
)
RETURNS TABLE (
    category TEXT,
    total DECIMAL(12,2),
    "numTransactions" BIGINT
)
AS $$
SELECT
    "category",
    SUM("transferAmount") AS total,
    COUNT(*) AS "numTransactions"
FROM "Transaction"
WHERE "appAccountId" = app_account_id
  AND EXTRACT(YEAR FROM "transferDate") = select_year
  AND EXTRACT(MONTH FROM "transferDate") = select_month
GROUP BY "category";
$$ LANGUAGE sql STABLE;

-- Update balance when a transaction is inserted or updated
CREATE OR REPLACE FUNCTION update_balance(
    bank_account_id UUID,
    p_change NUMERIC
)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE "BankAccount"
    SET balance = balance + p_change
    WHERE "bankAccountId" = bank_account_id;
END;
$$;

