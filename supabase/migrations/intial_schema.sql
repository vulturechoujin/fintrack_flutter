-- enable UUID generation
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

CREATE TABLE "PlaidAccount" (
  "plaidAccountId"            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  "appAccountId"              UUID REFERENCES "AppAccount"("appAccountId"),
  "plaidAccessTokenEncrypted" TEXT
);

CREATE TABLE "Transaction" (
  "transactionId"  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  "plaidAccountId" UUID REFERENCES "PlaidAccount"("plaidAccountId"),
  "appAccountId"   UUID REFERENCES "AppAccount"("appAccountId"),
  "transferAmount" FLOAT,
  "currency"       VARCHAR,
  "date"           TIMESTAMP,
  "transferType"   VARCHAR
);