ALTER TABLE "BankAccount"
ADD CONSTRAINT unique_user_account
UNIQUE ("appAccountId", "accountNumber");

ALTER TABLE "BankAccount"
ADD COLUMN "lastUpdatedAt" TIMESTAMP;

ALTER TABLE "Transaction"
DROP CONSTRAINT "Transaction_appAccountId_fkey",
ADD CONSTRAINT "Transaction_appAccountId_fkey"
FOREIGN KEY ("appAccountId")
REFERENCES "AppAccount"("appAccountId")
ON DELETE CASCADE
ON UPDATE CASCADE;

ALTER TABLE "Statement"
DROP CONSTRAINT "Statement_bankAccountId_fkey",
ADD CONSTRAINT "Statement_bankAccountId_fkey"
FOREIGN KEY ("bankAccountId")
REFERENCES "BankAccount"("bankAccountId")
ON DELETE CASCADE
ON UPDATE CASCADE;


ALTER TABLE "BankAccount"
DROP CONSTRAINT "BankAccount_appAccountId_fkey",
ADD CONSTRAINT "BankAccount_appAccountId_fkey"
FOREIGN KEY ("appAccountId")
REFERENCES "AppAccount"("appAccountId")
ON DELETE CASCADE
ON UPDATE CASCADE;


CREATE OR REPLACE VIEW expense_summary AS
SELECT
    "appAccountId",
    SUM("transferAmount") FILTER (WHERE "transferAmount" > 0) AS "totalInflow",
    SUM("transferAmount") FILTER (WHERE "transferAmount" < 0) AS "totalOutflow"
FROM "Transaction"
GROUP BY "appAccountId";

CREATE OR REPLACE FUNCTION expense_summary_in_range(
    start_date DATE,
    end_date DATE,
    appaccountid UUID
)
RETURNS TABLE (
    "totalInflow" DECIMAL(12,2),
    "totalOutflow" DECIMAL(12,2)
)
AS $$
SELECT
    COALESCE(SUM(CASE WHEN "transferAmount" > 0 THEN "transferAmount" ELSE 0 END), 0),
    COALESCE(SUM(CASE WHEN "transferAmount" < 0 THEN "transferAmount" ELSE 0 END), 0)
FROM "Transaction"
WHERE "appAccountId" = appaccountid
AND "transferDate" BETWEEN start_date AND end_date;
$$ LANGUAGE SQL;

ALTER TABLE "Statement"
ADD CONSTRAINT uq_statement_period
UNIQUE (
    "bankAccountId",
    "statementStartDate",
    "statementEndDate"
);

CREATE OR REPLACE VIEW expense_summary AS
SELECT
    "appAccountId",
    COALESCE(
        SUM("transferAmount") FILTER (WHERE "transferAmount" > 0),
        0
    ) AS "totalInflow",
    COALESCE(
        SUM("transferAmount") FILTER (WHERE "transferAmount" < 0),
        0
    ) AS "totalOutflow"
FROM "Transaction"
GROUP BY "appAccountId";