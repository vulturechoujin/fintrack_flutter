CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE "AppAccount" (
  "appAccountId"                UUID PRIMARY KEY REFERENCES auth.users(id),
  "displayName"                 VARCHAR,
  "googleAccountId"             VARCHAR UNIQUE,
  "profilePicture"              TEXT,
  "createdAt"                   TIMESTAMP DEFAULT NOW(),
  "lastLoginDate"               DATE,
  "linkedAt"                    TIMESTAMP,
  "googleRefreshTokenEncrypted" TEXT,
  "googleAccessTokenEncrypted"  TEXT,
  "isDeleted"                   BOOLEAN DEFAULT FALSE
);

CREATE TABLE "BankAccount" (
  "bankAccountId" UUID PRIMARY KEY,
  "appAccountId" UUID NOT NULL REFERENCES "AppAccount"("appAccountId"),
  "accountName" VARCHAR,
  "accountNumber" VARCHAR,
   "balance" DECIMAL(12,2) DEFAULT 0.00,
   "createdAt" TIMESTAMP DEFAULT NOW()
);

CREATE TABLE "Transaction" (
  "transactionId" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  "appAccountId" UUID NOT NULL REFERENCES "AppAccount"("appAccountId"),
  "bankAccountId" UUID NOT NULL REFERENCES "BankAccount"("bankAccountId"),
  "transferAmount" DECIMAL(12,2) NOT NULL,
  "currency" VARCHAR(3) DEFAULT 'USD',
  "transferDate" DATE NOT NULL,
  "merchantDescription" TEXT,
  "category" VARCHAR
);
CREATE TABLE "Statement" (
    "statementId" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "bankAccountId" UUID NOT NULL
        REFERENCES "BankAccount"("bankAccountId"),
    "statementStartDate" DATE,
    "statementEndDate" DATE,
    "openingBalance" DECIMAL(12,2),
    "closingBalance" DECIMAL(12,2),
    "fileName" TEXT,
    "uploadedAt" TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_bankaccount_appaccount
ON "BankAccount" ("appAccountId");

CREATE INDEX idx_transaction_type
ON "Transaction"("category");

CREATE INDEX idx_transaction_date
ON "Transaction"("transferDate");

CREATE INDEX idx_transaction_appaccount
ON "Transaction" ("appAccountId");

CREATE INDEX idx_statement_bankaccount
ON "Statement" ("bankAccountId");

CREATE VIEW transaction_total_by_account AS
SELECT
    "appAccountId",
    "category",
    SUM("transferAmount") AS total,
    COUNT(*) AS "numTransactions"
FROM "Transaction"
GROUP BY
    "appAccountId",
    "category";
  
CREATE VIEW expense_summary AS
SELECT
    "appAccountId",
    SUM("transferAmount") FILTER (WHERE "transferAmount" < 0) AS "totalInflow",
    SUM("transferAmount") FILTER (WHERE "transferAmount" > 0) AS "totalOutflow"
FROM "Transaction"
GROUP BY "appAccountId";

CREATE OR REPLACE FUNCTION expense_summary_in_range(
    start_date DATE,
    end_date DATE,
    appAccountId UUID
)
RETURNS TABLE (
    "totalInflow" DECIMAL(12,2),
    "totalOutflow" DECIMAL(12,2)
)
AS $$
    SELECT
        COALESCE(
            SUM(
                CASE
                    WHEN "transferAmount" > 0 THEN "transferAmount"
                    ELSE 0
                END
            ),
            0
        ) AS total_inflow,
        COALESCE(
            SUM(
                CASE
                    WHEN "transferAmount" < 0 THEN "transferAmount"
                    ELSE 0
                END
            ),
            0
        ) AS total_outflow
    FROM "Transaction"
    WHERE "appAccountId" = appAccountId
    AND ("transferDate" BETWEEN start_date AND end_date);
$$ LANGUAGE SQL;
