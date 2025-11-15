-- CreateEnum
CREATE TYPE "JobStatus" AS ENUM ('INITIALIZING', 'PROMPTS_LOADED', 'LLM_PROCESSING', 'LLM_PROCESSING_COMPLETE', 'ANALYZING', 'GENERATING_REPORT', 'COMPLETED', 'FAILED', 'FAILED_ANALYSIS');

-- CreateEnum
CREATE TYPE "ResponseStatus" AS ENUM ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED', 'RETRYING');

-- CreateEnum
CREATE TYPE "MentionType" AS ENUM ('DIRECT_ANSWER', 'SUPPORTING_REFERENCE', 'COMPARISON', 'SEMANTIC', 'INFERENCE');

-- CreateEnum
CREATE TYPE "Priority" AS ENUM ('HIGH', 'MEDIUM', 'LOW');

-- CreateEnum
CREATE TYPE "EffortLevel" AS ENUM ('LOW', 'MEDIUM', 'HIGH');

-- CreateTable
CREATE TABLE "AnalysisJob" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "clientCompanyName" TEXT NOT NULL,
    "industryCategory" TEXT,
    "status" "JobStatus" NOT NULL DEFAULT 'INITIALIZING',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completedAt" TIMESTAMP(3),
    "reportUrl" TEXT,
    "estimatedTime" TEXT,

    CONSTRAINT "AnalysisJob_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ClientNameVariation" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "variation" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ClientNameVariation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Prompt" (
    "id" TEXT NOT NULL,
    "promptText" TEXT NOT NULL,
    "promptType" TEXT,
    "category" TEXT,
    "orderIndex" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Prompt_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PromptResponse" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "promptId" TEXT NOT NULL,
    "llmProvider" TEXT NOT NULL,
    "llmModel" TEXT NOT NULL,
    "responseText" TEXT NOT NULL,
    "status" "ResponseStatus" NOT NULL DEFAULT 'PENDING',
    "timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PromptResponse_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ClientMention" (
    "id" TEXT NOT NULL,
    "responseId" TEXT NOT NULL,
    "mentionPosition" INTEGER NOT NULL,
    "mentionContext" TEXT NOT NULL,
    "mentionType" "MentionType" NOT NULL,
    "ranking" INTEGER,
    "points" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ClientMention_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Competitor" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "industry" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Competitor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CompetitorVariation" (
    "id" TEXT NOT NULL,
    "competitorId" TEXT NOT NULL,
    "variation" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CompetitorVariation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "JobCompetitor" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "competitorId" TEXT NOT NULL,
    "totalMentions" INTEGER NOT NULL DEFAULT 0,
    "totalScore" INTEGER NOT NULL DEFAULT 0,
    "avgPosition" DOUBLE PRECISION,
    "ranking" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "JobCompetitor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CompetitorMention" (
    "id" TEXT NOT NULL,
    "responseId" TEXT NOT NULL,
    "competitorId" TEXT NOT NULL,
    "mentionPosition" INTEGER NOT NULL,
    "mentionContext" TEXT NOT NULL,
    "ranking" INTEGER NOT NULL,
    "points" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CompetitorMention_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LLMScore" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "llmProvider" TEXT NOT NULL,
    "llmModel" TEXT NOT NULL,
    "totalPoints" INTEGER NOT NULL,
    "maxPoints" INTEGER NOT NULL DEFAULT 1500,
    "appearanceRate" DOUBLE PRECISION NOT NULL,
    "avgPosition" DOUBLE PRECISION,
    "totalMentions" INTEGER NOT NULL,
    "consistencyScore" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LLMScore_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CategoryScore" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "appearanceRate" DOUBLE PRECISION NOT NULL,
    "avgPosition" DOUBLE PRECISION,
    "totalPoints" INTEGER NOT NULL,
    "consistencyScore" DOUBLE PRECISION,
    "status" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CategoryScore_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DashboardData" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "overallScore" DOUBLE PRECISION NOT NULL,
    "appearanceRate" DOUBLE PRECISION NOT NULL,
    "competitiveRank" INTEGER NOT NULL,
    "totalMentions" INTEGER NOT NULL,
    "avgPosition" DOUBLE PRECISION NOT NULL,
    "llmBreakdown" JSONB NOT NULL,
    "categoryBreakdown" JSONB NOT NULL,
    "competitiveMatrix" JSONB NOT NULL,
    "mentionContexts" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "DashboardData_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ChartData" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "chartType" TEXT NOT NULL,
    "chartTitle" TEXT NOT NULL,
    "data" JSONB NOT NULL,
    "config" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ChartData_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Recommendation" (
    "id" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "priority" "Priority" NOT NULL,
    "title" TEXT NOT NULL,
    "currentState" TEXT NOT NULL,
    "targetState" TEXT NOT NULL,
    "actionItems" JSONB NOT NULL,
    "expectedImpact" TEXT NOT NULL,
    "timeline" TEXT NOT NULL,
    "effortLevel" "EffortLevel" NOT NULL,
    "successMetric" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "orderIndex" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Recommendation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ErrorLog" (
    "id" TEXT NOT NULL,
    "jobId" TEXT,
    "errorType" TEXT NOT NULL,
    "errorMessage" TEXT NOT NULL,
    "stackTrace" TEXT,
    "context" JSONB,
    "retryCount" INTEGER NOT NULL DEFAULT 0,
    "resolved" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ErrorLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "APIUsageLog" (
    "id" TEXT NOT NULL,
    "jobId" TEXT,
    "llmProvider" TEXT NOT NULL,
    "llmModel" TEXT NOT NULL,
    "promptCount" INTEGER NOT NULL,
    "tokensUsed" INTEGER,
    "cost" DOUBLE PRECISION,
    "timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "APIUsageLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "name" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "AnalysisJob_userId_idx" ON "AnalysisJob"("userId");

-- CreateIndex
CREATE INDEX "AnalysisJob_status_idx" ON "AnalysisJob"("status");

-- CreateIndex
CREATE INDEX "AnalysisJob_createdAt_idx" ON "AnalysisJob"("createdAt");

-- CreateIndex
CREATE INDEX "ClientNameVariation_jobId_idx" ON "ClientNameVariation"("jobId");

-- CreateIndex
CREATE INDEX "Prompt_category_idx" ON "Prompt"("category");

-- CreateIndex
CREATE INDEX "Prompt_orderIndex_idx" ON "Prompt"("orderIndex");

-- CreateIndex
CREATE INDEX "PromptResponse_jobId_idx" ON "PromptResponse"("jobId");

-- CreateIndex
CREATE INDEX "PromptResponse_promptId_idx" ON "PromptResponse"("promptId");

-- CreateIndex
CREATE INDEX "PromptResponse_llmProvider_llmModel_idx" ON "PromptResponse"("llmProvider", "llmModel");

-- CreateIndex
CREATE INDEX "PromptResponse_status_idx" ON "PromptResponse"("status");

-- CreateIndex
CREATE UNIQUE INDEX "ClientMention_responseId_key" ON "ClientMention"("responseId");

-- CreateIndex
CREATE INDEX "ClientMention_responseId_idx" ON "ClientMention"("responseId");

-- CreateIndex
CREATE INDEX "ClientMention_ranking_idx" ON "ClientMention"("ranking");

-- CreateIndex
CREATE UNIQUE INDEX "Competitor_name_key" ON "Competitor"("name");

-- CreateIndex
CREATE INDEX "Competitor_name_idx" ON "Competitor"("name");

-- CreateIndex
CREATE INDEX "CompetitorVariation_competitorId_idx" ON "CompetitorVariation"("competitorId");

-- CreateIndex
CREATE INDEX "JobCompetitor_jobId_idx" ON "JobCompetitor"("jobId");

-- CreateIndex
CREATE INDEX "JobCompetitor_competitorId_idx" ON "JobCompetitor"("competitorId");

-- CreateIndex
CREATE UNIQUE INDEX "JobCompetitor_jobId_competitorId_key" ON "JobCompetitor"("jobId", "competitorId");

-- CreateIndex
CREATE INDEX "CompetitorMention_responseId_idx" ON "CompetitorMention"("responseId");

-- CreateIndex
CREATE INDEX "CompetitorMention_competitorId_idx" ON "CompetitorMention"("competitorId");

-- CreateIndex
CREATE INDEX "CompetitorMention_ranking_idx" ON "CompetitorMention"("ranking");

-- CreateIndex
CREATE INDEX "LLMScore_jobId_idx" ON "LLMScore"("jobId");

-- CreateIndex
CREATE UNIQUE INDEX "LLMScore_jobId_llmProvider_llmModel_key" ON "LLMScore"("jobId", "llmProvider", "llmModel");

-- CreateIndex
CREATE INDEX "CategoryScore_jobId_idx" ON "CategoryScore"("jobId");

-- CreateIndex
CREATE UNIQUE INDEX "CategoryScore_jobId_category_key" ON "CategoryScore"("jobId", "category");

-- CreateIndex
CREATE UNIQUE INDEX "DashboardData_jobId_key" ON "DashboardData"("jobId");

-- CreateIndex
CREATE INDEX "DashboardData_jobId_idx" ON "DashboardData"("jobId");

-- CreateIndex
CREATE INDEX "ChartData_jobId_idx" ON "ChartData"("jobId");

-- CreateIndex
CREATE INDEX "ChartData_chartType_idx" ON "ChartData"("chartType");

-- CreateIndex
CREATE INDEX "Recommendation_jobId_idx" ON "Recommendation"("jobId");

-- CreateIndex
CREATE INDEX "Recommendation_priority_idx" ON "Recommendation"("priority");

-- CreateIndex
CREATE INDEX "ErrorLog_jobId_idx" ON "ErrorLog"("jobId");

-- CreateIndex
CREATE INDEX "ErrorLog_errorType_idx" ON "ErrorLog"("errorType");

-- CreateIndex
CREATE INDEX "ErrorLog_resolved_idx" ON "ErrorLog"("resolved");

-- CreateIndex
CREATE INDEX "APIUsageLog_jobId_idx" ON "APIUsageLog"("jobId");

-- CreateIndex
CREATE INDEX "APIUsageLog_llmProvider_idx" ON "APIUsageLog"("llmProvider");

-- CreateIndex
CREATE INDEX "APIUsageLog_timestamp_idx" ON "APIUsageLog"("timestamp");

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE INDEX "User_email_idx" ON "User"("email");

-- AddForeignKey
ALTER TABLE "ClientNameVariation" ADD CONSTRAINT "ClientNameVariation_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PromptResponse" ADD CONSTRAINT "PromptResponse_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PromptResponse" ADD CONSTRAINT "PromptResponse_promptId_fkey" FOREIGN KEY ("promptId") REFERENCES "Prompt"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClientMention" ADD CONSTRAINT "ClientMention_responseId_fkey" FOREIGN KEY ("responseId") REFERENCES "PromptResponse"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CompetitorVariation" ADD CONSTRAINT "CompetitorVariation_competitorId_fkey" FOREIGN KEY ("competitorId") REFERENCES "Competitor"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JobCompetitor" ADD CONSTRAINT "JobCompetitor_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "JobCompetitor" ADD CONSTRAINT "JobCompetitor_competitorId_fkey" FOREIGN KEY ("competitorId") REFERENCES "Competitor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CompetitorMention" ADD CONSTRAINT "CompetitorMention_responseId_fkey" FOREIGN KEY ("responseId") REFERENCES "PromptResponse"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CompetitorMention" ADD CONSTRAINT "CompetitorMention_competitorId_fkey" FOREIGN KEY ("competitorId") REFERENCES "Competitor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LLMScore" ADD CONSTRAINT "LLMScore_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CategoryScore" ADD CONSTRAINT "CategoryScore_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DashboardData" ADD CONSTRAINT "DashboardData_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ChartData" ADD CONSTRAINT "ChartData_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Recommendation" ADD CONSTRAINT "Recommendation_jobId_fkey" FOREIGN KEY ("jobId") REFERENCES "AnalysisJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;
