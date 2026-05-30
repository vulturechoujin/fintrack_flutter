-- Up Migration
ALTER TABLE "PlaidAccount" ADD COLUMN cursor TEXT DEFAULT '';

-- Down Migration
-- ALTER TABLE "PlaidAccount" DROP COLUMN cursor;