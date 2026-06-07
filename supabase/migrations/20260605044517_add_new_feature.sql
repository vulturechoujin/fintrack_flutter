-- Create Notification table
CREATE TABLE IF NOT EXISTS "Notification" (
    "notificationId" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "appAccountId" UUID NOT NULL,
    "notificationType" UUID NOT NULL,
    "notificationTitle" VARCHAR(120) NOT NULL,
    "notificationMessage" TEXT NOT NULL,
    "notificationIsRead" BOOLEAN DEFAULT FALSE,
    "notificationCreatedAt" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notification_account FOREIGN KEY ("appAccountId") REFERENCES "AppAccount"("appAccountId") ON DELETE CASCADE
);

-- Create Goal table
CREATE TABLE IF NOT EXISTS "Goal" (
    "goalId" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "appAccountId" UUID NOT NULL,
    "targetAmount" FLOAT NOT NULL,
    "currentAmount" FLOAT DEFAULT 0,
    "targetDate" TIME NOT NULL,
    "levelImportance" INTEGER,
    "goalCreatedAt" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_goal_account FOREIGN KEY ("appAccountId") REFERENCES "AppAccount"("appAccountId") ON DELETE CASCADE
);

-- Create indexes for better query performance
CREATE INDEX idx_notification_appAccountId ON "Notification"("appAccountId");
CREATE INDEX idx_notification_isRead ON "Notification"("notificationIsRead");
CREATE INDEX idx_goal_appAccountId ON "Goal"("appAccountId");
CREATE INDEX idx_transaction_transactionDate ON "Transaction"("transferDate");

-- Create CategorySummary view
CREATE VIEW "CategorySummary" AS
SELECT
    plaidAccountChecking,
    "transferType",
    SUM("transferAmount") AS total
FROM "Transaction"
GROUP BY "transferType";

-- Add createdAt column
ALTER TABLE "PlaidAccount"
ADD COLUMN "plaidAccountCreatedAt" TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE "Transaction"
ADD COLUMN "transactionCreatedAt" TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

