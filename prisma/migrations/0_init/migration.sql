-- NexGenLife Initial Migration
-- Generated for Prisma deploy on Render.com

-- Enums
CREATE TYPE "UserRole" AS ENUM ('USER', 'ADMIN', 'SUPPORT');
CREATE TYPE "UserStatus" AS ENUM ('ACTIVE', 'SUSPENDED', 'DELETED', 'PENDING_VERIFICATION');
CREATE TYPE "SubscriptionPlan" AS ENUM ('STARTER', 'PROFESSIONAL', 'ENTERPRISE');
CREATE TYPE "SubscriptionStatus" AS ENUM ('ACTIVE', 'CANCELLED', 'PAST_DUE', 'TRIALING', 'INCOMPLETE', 'UNPAID');
CREATE TYPE "DocumentStatus" AS ENUM ('GENERATING', 'COMPLETED', 'FAILED');
CREATE TYPE "OAuthProvider" AS ENUM ('GOOGLE', 'GITHUB', 'MICROSOFT');
CREATE TYPE "AuditAction" AS ENUM (
  'USER_REGISTERED', 'USER_LOGIN', 'USER_LOGOUT', 'USER_LOGIN_FAILED',
  'USER_PASSWORD_CHANGED', 'USER_PASSWORD_RESET_REQUESTED', 'USER_EMAIL_VERIFIED',
  'MFA_ENABLED', 'MFA_DISABLED', 'MFA_VERIFIED', 'OAUTH_LINKED', 'OAUTH_LOGIN',
  'USER_PROFILE_UPDATED', 'USER_DELETED', 'USER_SUSPENDED', 'USER_DATA_EXPORTED',
  'CONSENT_RECORDED', 'DOCUMENT_GENERATED', 'DOCUMENT_EXPORTED', 'DOCUMENT_DELETED',
  'SUBSCRIPTION_CREATED', 'SUBSCRIPTION_UPDATED', 'SUBSCRIPTION_CANCELLED',
  'PAYMENT_SUCCEEDED', 'PAYMENT_FAILED', 'ADMIN_ACTION', 'RATE_LIMIT_HIT',
  'SUSPICIOUS_ACTIVITY'
);
CREATE TYPE "DataRegion" AS ENUM ('EU', 'US', 'UK', 'APAC', 'AFRICA', 'GLOBAL');

-- Users
CREATE TABLE "users" (
  "id"                     TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "email"                  TEXT NOT NULL,
  "passwordHash"           TEXT,
  "emailVerified"          BOOLEAN NOT NULL DEFAULT false,
  "emailVerifiedAt"        TIMESTAMP(3),
  "role"                   "UserRole" NOT NULL DEFAULT 'USER',
  "status"                 "UserStatus" NOT NULL DEFAULT 'PENDING_VERIFICATION',
  "fullName"               TEXT,
  "organisation"           TEXT,
  "jobTitle"               TEXT,
  "country"                TEXT,
  "phone"                  TEXT,
  "avatarUrl"              TEXT,
  "mfaEnabled"             BOOLEAN NOT NULL DEFAULT false,
  "mfaSecret"              TEXT,
  "mfaEnabledAt"           TIMESTAMP(3),
  "privacyPolicyAccepted"  BOOLEAN NOT NULL DEFAULT false,
  "privacyPolicyVersion"   TEXT,
  "privacyAcceptedAt"      TIMESTAMP(3),
  "termsAcceptedAt"        TIMESTAMP(3),
  "dataRegion"             "DataRegion" NOT NULL DEFAULT 'GLOBAL',
  "marketingConsent"       BOOLEAN NOT NULL DEFAULT false,
  "marketingConsentAt"     TIMESTAMP(3),
  "dataRetentionUntil"     TIMESTAMP(3),
  "deletionRequestedAt"    TIMESTAMP(3),
  "lastLoginAt"            TIMESTAMP(3),
  "lastLoginIp"            TEXT,
  "loginCount"             INTEGER NOT NULL DEFAULT 0,
  "createdAt"              TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt"              TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");
CREATE INDEX "users_status_idx" ON "users"("status");
CREATE INDEX "users_createdAt_idx" ON "users"("createdAt");

-- OAuth Accounts
CREATE TABLE "oauth_accounts" (
  "id"                TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"            TEXT NOT NULL,
  "provider"          "OAuthProvider" NOT NULL,
  "providerAccountId" TEXT NOT NULL,
  "accessToken"       TEXT,
  "refreshToken"      TEXT,
  "idToken"           TEXT,
  "tokenExpiry"       TIMESTAMP(3),
  "scope"             TEXT,
  "profileData"       JSONB,
  "createdAt"         TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt"         TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "oauth_accounts_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "oauth_accounts_provider_providerAccountId_key" ON "oauth_accounts"("provider","providerAccountId");
CREATE UNIQUE INDEX "oauth_accounts_userId_provider_key" ON "oauth_accounts"("userId","provider");
CREATE INDEX "oauth_accounts_userId_idx" ON "oauth_accounts"("userId");

-- Sessions
CREATE TABLE "sessions" (
  "id"           TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"       TEXT NOT NULL,
  "refreshToken" TEXT NOT NULL,
  "userAgent"    TEXT,
  "ipAddress"    TEXT,
  "isValid"      BOOLEAN NOT NULL DEFAULT true,
  "expiresAt"    TIMESTAMP(3) NOT NULL,
  "createdAt"    TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "lastUsedAt"   TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "sessions_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "sessions_refreshToken_key" ON "sessions"("refreshToken");
CREATE INDEX "sessions_userId_idx" ON "sessions"("userId");
CREATE INDEX "sessions_expiresAt_idx" ON "sessions"("expiresAt");

-- Password Resets
CREATE TABLE "password_resets" (
  "id"        TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"    TEXT NOT NULL,
  "token"     TEXT NOT NULL,
  "usedAt"    TIMESTAMP(3),
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "password_resets_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "password_resets_token_key" ON "password_resets"("token");
CREATE INDEX "password_resets_userId_idx" ON "password_resets"("userId");

-- Email Verifications
CREATE TABLE "email_verifications" (
  "id"        TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"    TEXT NOT NULL,
  "token"     TEXT NOT NULL,
  "usedAt"    TIMESTAMP(3),
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "email_verifications_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "email_verifications_token_key" ON "email_verifications"("token");

-- Subscriptions
CREATE TABLE "subscriptions" (
  "id"                   TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"               TEXT NOT NULL,
  "plan"                 "SubscriptionPlan" NOT NULL,
  "status"               "SubscriptionStatus" NOT NULL,
  "stripeCustomerId"     TEXT,
  "stripeSubscriptionId" TEXT,
  "stripePriceId"        TEXT,
  "currentPeriodStart"   TIMESTAMP(3),
  "currentPeriodEnd"     TIMESTAMP(3),
  "cancelAtPeriodEnd"    BOOLEAN NOT NULL DEFAULT false,
  "cancelledAt"          TIMESTAMP(3),
  "trialStart"           TIMESTAMP(3),
  "trialEnd"             TIMESTAMP(3),
  "docsUsedThisMonth"    INTEGER NOT NULL DEFAULT 0,
  "docsLimitPerMonth"    INTEGER NOT NULL DEFAULT 10,
  "lastUsageResetAt"     TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "createdAt"            TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt"            TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "subscriptions_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "subscriptions_userId_key" ON "subscriptions"("userId");
CREATE UNIQUE INDEX "subscriptions_stripeCustomerId_key" ON "subscriptions"("stripeCustomerId");
CREATE UNIQUE INDEX "subscriptions_stripeSubscriptionId_key" ON "subscriptions"("stripeSubscriptionId");
CREATE INDEX "subscriptions_status_idx" ON "subscriptions"("status");

-- Payments
CREATE TABLE "payments" (
  "id"                    TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "subscriptionId"        TEXT NOT NULL,
  "stripePaymentIntentId" TEXT,
  "stripeInvoiceId"       TEXT,
  "amount"                INTEGER NOT NULL,
  "currency"              TEXT NOT NULL DEFAULT 'usd',
  "status"                TEXT NOT NULL,
  "paidAt"                TIMESTAMP(3),
  "failureReason"         TEXT,
  "receiptUrl"            TEXT,
  "createdAt"             TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "payments_stripePaymentIntentId_key" ON "payments"("stripePaymentIntentId");
CREATE UNIQUE INDEX "payments_stripeInvoiceId_key" ON "payments"("stripeInvoiceId");
CREATE INDEX "payments_subscriptionId_idx" ON "payments"("subscriptionId");

-- Documents
CREATE TABLE "documents" (
  "id"             TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"         TEXT NOT NULL,
  "title"          TEXT NOT NULL,
  "documentType"   TEXT NOT NULL,
  "jurisdiction"   TEXT NOT NULL,
  "product"        TEXT,
  "indication"     TEXT,
  "promptUsed"     TEXT,
  "content"        TEXT,
  "status"         "DocumentStatus" NOT NULL DEFAULT 'GENERATING',
  "tokenCount"     INTEGER,
  "generationMs"   INTEGER,
  "modelUsed"      TEXT,
  "exportedAt"     TIMESTAMP(3),
  "exportFormat"   TEXT,
  "deletedAt"      TIMESTAMP(3),
  "createdAt"      TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt"      TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "documents_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "documents_userId_idx" ON "documents"("userId");
CREATE INDEX "documents_status_idx" ON "documents"("status");
CREATE INDEX "documents_createdAt_idx" ON "documents"("createdAt");
CREATE INDEX "documents_deletedAt_idx" ON "documents"("deletedAt");

-- API Keys
CREATE TABLE "api_keys" (
  "id"         TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"     TEXT NOT NULL,
  "name"       TEXT NOT NULL,
  "keyHash"    TEXT NOT NULL,
  "keyPrefix"  TEXT NOT NULL,
  "lastUsedAt" TIMESTAMP(3),
  "expiresAt"  TIMESTAMP(3),
  "isActive"   BOOLEAN NOT NULL DEFAULT true,
  "createdAt"  TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "api_keys_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "api_keys_keyHash_key" ON "api_keys"("keyHash");
CREATE INDEX "api_keys_userId_idx" ON "api_keys"("userId");

-- Audit Logs
CREATE TABLE "audit_logs" (
  "id"            TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"        TEXT,
  "action"        "AuditAction" NOT NULL,
  "resource"      TEXT,
  "resourceId"    TEXT,
  "ipAddress"     TEXT,
  "userAgent"     TEXT,
  "success"       BOOLEAN NOT NULL DEFAULT true,
  "failureReason" TEXT,
  "metadata"      JSONB,
  "dataRegion"    "DataRegion" NOT NULL DEFAULT 'GLOBAL',
  "retainUntil"   TIMESTAMP(3) NOT NULL,
  "createdAt"     TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "audit_logs_userId_idx" ON "audit_logs"("userId");
CREATE INDEX "audit_logs_action_idx" ON "audit_logs"("action");
CREATE INDEX "audit_logs_createdAt_idx" ON "audit_logs"("createdAt");
CREATE INDEX "audit_logs_retainUntil_idx" ON "audit_logs"("retainUntil");

-- Data Exports
CREATE TABLE "data_exports" (
  "id"          TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "userId"      TEXT NOT NULL,
  "requestedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "completedAt" TIMESTAMP(3),
  "expiresAt"   TIMESTAMP(3),
  "downloadUrl" TEXT,
  "status"      TEXT NOT NULL DEFAULT 'PENDING',
  CONSTRAINT "data_exports_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "data_exports_userId_idx" ON "data_exports"("userId");

-- Enterprise Inquiries
CREATE TABLE "enterprise_inquiries" (
  "id"           TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "name"         TEXT NOT NULL,
  "email"        TEXT NOT NULL,
  "organisation" TEXT NOT NULL,
  "teamSize"     TEXT,
  "message"      TEXT NOT NULL,
  "status"       TEXT NOT NULL DEFAULT 'NEW',
  "assignedTo"   TEXT,
  "notes"        TEXT,
  "createdAt"    TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt"    TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "enterprise_inquiries_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "enterprise_inquiries_email_idx" ON "enterprise_inquiries"("email");
CREATE INDEX "enterprise_inquiries_status_idx" ON "enterprise_inquiries"("status");

-- Policy Versions
CREATE TABLE "policy_versions" (
  "id"          TEXT NOT NULL DEFAULT gen_random_uuid()::text,
  "type"        TEXT NOT NULL,
  "version"     TEXT NOT NULL,
  "content"     TEXT NOT NULL,
  "effectiveAt" TIMESTAMP(3) NOT NULL,
  "createdAt"   TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "policy_versions_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "policy_versions_type_version_key" ON "policy_versions"("type","version");

-- Foreign Keys
ALTER TABLE "oauth_accounts"      ADD CONSTRAINT "oauth_accounts_userId_fkey"      FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
ALTER TABLE "sessions"            ADD CONSTRAINT "sessions_userId_fkey"            FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
ALTER TABLE "password_resets"     ADD CONSTRAINT "password_resets_userId_fkey"     FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
ALTER TABLE "email_verifications" ADD CONSTRAINT "email_verifications_userId_fkey" FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
ALTER TABLE "subscriptions"       ADD CONSTRAINT "subscriptions_userId_fkey"       FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
ALTER TABLE "payments"            ADD CONSTRAINT "payments_subscriptionId_fkey"    FOREIGN KEY ("subscriptionId") REFERENCES "subscriptions"("id");
ALTER TABLE "documents"           ADD CONSTRAINT "documents_userId_fkey"           FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
ALTER TABLE "api_keys"            ADD CONSTRAINT "api_keys_userId_fkey"            FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
ALTER TABLE "audit_logs"          ADD CONSTRAINT "audit_logs_userId_fkey"          FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE SET NULL;
ALTER TABLE "data_exports"        ADD CONSTRAINT "data_exports_userId_fkey"        FOREIGN KEY ("userId")         REFERENCES "users"("id")         ON DELETE CASCADE;
