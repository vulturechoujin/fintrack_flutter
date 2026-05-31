ALTER TABLE "PlaidAccount" ADD COLUMN "plaidItemId" TEXT;

ALTER TABLE "PlaidAccount"
DROP CONSTRAINT "PlaidAccount_appAccountId_fkey";

ALTER TABLE "PlaidAccount"
ADD CONSTRAINT "PlaidAccount_appAccountId_fkey"
FOREIGN KEY ("appAccountId")
REFERENCES "AppAccount"("appAccountId")
ON DELETE CASCADE
ON UPDATE CASCADE;

ALTER TABLE "Transaction"
DROP CONSTRAINT "Transaction_plaidAccountChecking_fkey";

ALTER TABLE "Transaction"
ADD CONSTRAINT "Transaction_plaidAccountChecking_fkey"
FOREIGN KEY ("plaidAccountChecking")
REFERENCES "PlaidAccount"("plaidAccountChecking")
ON DELETE CASCADE
ON UPDATE CASCADE;
