-- CreateEnum
CREATE TYPE "AccommodationType" AS ENUM ('APARTMENT', 'SHARED');

-- CreateEnum
CREATE TYPE "AccommodationStatus" AS ENUM ('CORRECT', 'INCORRECT', 'UNDER_REVIEW', 'ADJUSTED');

-- CreateEnum
CREATE TYPE "BillingStatus" AS ENUM ('DRAFT', 'PENDING_REVIEW', 'UNDER_REVIEW', 'APPROVED', 'REJECTED', 'SENT_TO_INSURANCE', 'PAID', 'CANCELLED');

-- CreateEnum
CREATE TYPE "PaymentStatus" AS ENUM ('PENDING', 'PROCESSING', 'PAID', 'FAILED', 'REFUNDED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "ItemCategory" AS ENUM ('PROCEDURE', 'MATERIAL', 'MEDICATION', 'ACCOMMODATION', 'PROFESSIONAL_FEE', 'HOSPITAL_FEE', 'EXAM', 'OTHER');

-- CreateEnum
CREATE TYPE "ItemType" AS ENUM ('SURGICAL_PROCEDURE', 'DIAGNOSTIC_PROCEDURE', 'THERAPEUTIC_PROCEDURE', 'SURGICAL_MATERIAL', 'PROSTHESIS', 'MEDICATION', 'DAILY_ACCOMMODATION', 'PROFESSIONAL_HONORARIUM', 'HOSPITAL_TAX', 'LABORATORY_EXAM', 'IMAGE_EXAM', 'OTHER');

-- CreateEnum
CREATE TYPE "RiskLevel" AS ENUM ('LOW', 'MEDIUM', 'HIGH', 'VERY_HIGH');

-- CreateEnum
CREATE TYPE "CoverageType" AS ENUM ('INCLUDED', 'EXTRA_PACKAGE', 'NOT_COVERED', 'REQUIRES_AUTHORIZATION');

-- CreateEnum
CREATE TYPE "ItemStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'UNDER_REVIEW', 'CANCELLED');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('INSURANCE', 'CASH', 'CREDIT_CARD', 'DEBIT_CARD', 'BANK_TRANSFER', 'CHECK', 'PIX');

-- CreateEnum
CREATE TYPE "AdjustmentType" AS ENUM ('DISCOUNT', 'SURCHARGE', 'CORRECTION', 'REFUND', 'PENALTY');

-- CreateEnum
CREATE TYPE "InsuranceType" AS ENUM ('HEALTH_PLAN', 'PRIVATE_INSURANCE', 'PUBLIC_INSURANCE', 'SELF_PAY');

-- CreateEnum
CREATE TYPE "RuleCategory" AS ENUM ('VALIDATION', 'PRICING', 'COVERAGE', 'ACCOMMODATION', 'DISCOUNT', 'SURCHARGE');

-- CreateTable
CREATE TABLE "billing_accounts" (
    "id" TEXT NOT NULL,
    "patientId" TEXT NOT NULL,
    "accountNumber" TEXT NOT NULL,
    "insurancePlan" TEXT NOT NULL,
    "insuranceNumber" TEXT NOT NULL,
    "insuranceValidity" TIMESTAMP(3) NOT NULL,
    "accommodationType" "AccommodationType" NOT NULL,
    "currentAccommodation" "AccommodationType" NOT NULL,
    "accommodationStatus" "AccommodationStatus" NOT NULL DEFAULT 'CORRECT',
    "subtotal" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "taxes" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "discounts" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "totalAmount" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "status" "BillingStatus" NOT NULL DEFAULT 'DRAFT',
    "paymentStatus" "PaymentStatus" NOT NULL DEFAULT 'PENDING',
    "admissionDate" TIMESTAMP(3) NOT NULL,
    "dischargeDate" TIMESTAMP(3),
    "dueDate" TIMESTAMP(3),
    "paidDate" TIMESTAMP(3),
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "billing_accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "billing_items" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "category" "ItemCategory" NOT NULL,
    "type" "ItemType" NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 1,
    "unitPrice" DECIMAL(10,2) NOT NULL,
    "totalPrice" DECIMAL(10,2) NOT NULL,
    "discountPercent" DECIMAL(5,2),
    "discountAmount" DECIMAL(10,2),
    "finalPrice" DECIMAL(10,2) NOT NULL,
    "port" INTEGER,
    "riskLevel" "RiskLevel" NOT NULL DEFAULT 'LOW',
    "coverage" "CoverageType" NOT NULL DEFAULT 'INCLUDED',
    "status" "ItemStatus" NOT NULL DEFAULT 'PENDING',
    "billingAccountId" TEXT NOT NULL,
    "procedureId" TEXT,
    "materialId" TEXT,
    "serviceDate" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "billing_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payments" (
    "id" TEXT NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    "method" "PaymentMethod" NOT NULL,
    "status" "PaymentStatus" NOT NULL DEFAULT 'PENDING',
    "transactionId" TEXT,
    "billingAccountId" TEXT NOT NULL,
    "paymentDate" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "processedDate" TIMESTAMP(3),
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "billing_adjustments" (
    "id" TEXT NOT NULL,
    "type" "AdjustmentType" NOT NULL,
    "reason" TEXT NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "adjustmentDate" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "adjustedBy" TEXT NOT NULL,
    "billingAccountId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "billing_adjustments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "insurance_plans" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "type" "InsuranceType" NOT NULL,
    "coverage" JSONB NOT NULL,
    "accommodationRules" JSONB NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "insurance_plans_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "coverage_rules" (
    "id" TEXT NOT NULL,
    "insurancePlanId" TEXT NOT NULL,
    "procedureCode" TEXT NOT NULL,
    "materialCode" TEXT,
    "coveragePercent" DECIMAL(5,2) NOT NULL,
    "maxAmount" DECIMAL(10,2),
    "requiresAuth" BOOLEAN NOT NULL DEFAULT false,
    "conditions" JSONB,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "coverage_rules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "billing_rules" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "category" "RuleCategory" NOT NULL,
    "conditions" JSONB NOT NULL,
    "actions" JSONB NOT NULL,
    "priority" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "billing_rules_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "billing_accounts_accountNumber_key" ON "billing_accounts"("accountNumber");

-- CreateIndex
CREATE UNIQUE INDEX "insurance_plans_name_key" ON "insurance_plans"("name");

-- CreateIndex
CREATE UNIQUE INDEX "insurance_plans_code_key" ON "insurance_plans"("code");

-- AddForeignKey
ALTER TABLE "billing_items" ADD CONSTRAINT "billing_items_billingAccountId_fkey" FOREIGN KEY ("billingAccountId") REFERENCES "billing_accounts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_billingAccountId_fkey" FOREIGN KEY ("billingAccountId") REFERENCES "billing_accounts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "billing_adjustments" ADD CONSTRAINT "billing_adjustments_billingAccountId_fkey" FOREIGN KEY ("billingAccountId") REFERENCES "billing_accounts"("id") ON DELETE CASCADE ON UPDATE CASCADE;
