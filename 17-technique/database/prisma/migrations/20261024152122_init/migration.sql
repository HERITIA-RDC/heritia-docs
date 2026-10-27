-- Extensions required by the schema and by Prisma shadow databases.
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;

-- CreateEnum
CREATE TYPE "NodeType" AS ENUM ('TOPIC', 'PERSON', 'PLACE', 'ORGANIZATION', 'EVENT', 'PERIOD', 'LANGUAGE', 'HERITAGE_ITEM', 'PRACTICE', 'CONCEPT', 'MOVEMENT', 'POLITICAL_ENTITY');

-- CreateEnum
CREATE TYPE "PublicationStatus" AS ENUM ('DRAFT', 'NEEDS_REVIEW', 'VERIFIED', 'CONTESTED', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "ClaimKind" AS ENUM ('FACT', 'INTERPRETATION', 'TESTIMONY', 'HYPOTHESIS', 'APPROXIMATE_DATE', 'CONTRADICTION', 'UNKNOWN', 'NEEDS_VERIFICATION');

-- CreateEnum
CREATE TYPE "Confidence" AS ENUM ('LOW', 'MEDIUM', 'HIGH');

-- CreateEnum
CREATE TYPE "SourceType" AS ENUM ('BOOK', 'BOOK_CHAPTER', 'ACADEMIC_ARTICLE', 'ARCHIVE', 'OFFICIAL_DOCUMENT', 'MUSEUM_PUBLICATION', 'WEB_PAGE', 'MAP', 'IMAGE', 'AUDIO', 'VIDEO', 'AI_WORKING_NOTE', 'OTHER');

-- CreateEnum
CREATE TYPE "SourceStatus" AS ENUM ('INVENTORY_ONLY', 'PARTIALLY_ANALYZED', 'ANALYZED', 'METADATA_ONLY', 'NEEDS_OCR', 'NEEDS_TRANSCRIPTION', 'RESEARCH_LEAD_ONLY', 'OUT_OF_SCOPE', 'EXCLUDED_AS_EVIDENCE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "RightsStatus" AS ENUM ('UNKNOWN', 'COPYRIGHTED', 'PERMISSION_GRANTED', 'PUBLIC_DOMAIN', 'RESTRICTED');

-- CreateEnum
CREATE TYPE "ExperienceType" AS ENUM ('ARTICLE', 'QUIZ', 'MAP', 'TIMELINE', 'ADVENTURE', 'EXHIBITION', 'LEARNING_PATH');

-- CreateEnum
CREATE TYPE "IngestionStatus" AS ENUM ('RUNNING', 'SUCCEEDED', 'FAILED', 'ROLLED_BACK');

-- CreateEnum
CREATE TYPE "QuizQuestionType" AS ENUM ('SINGLE_CHOICE', 'MULTIPLE_CHOICE', 'TRUE_FALSE', 'SOURCE_CLASSIFICATION');

-- CreateEnum
CREATE TYPE "QuizAttemptStatus" AS ENUM ('STARTED', 'SUBMITTED', 'ABANDONED', 'INVALIDATED');

-- CreateEnum
CREATE TYPE "WorkflowStatus" AS ENUM ('DRAFT', 'SUBMITTED', 'IN_REVIEW', 'CHANGES_REQUESTED', 'APPROVED', 'SCHEDULED', 'PUBLISHED', 'REJECTED', 'WITHDRAWN', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "RevisionOrigin" AS ENUM ('GIT_IMPORT', 'ADMIN_EDITOR');

-- CreateEnum
CREATE TYPE "EditorialContentType" AS ENUM ('KNOWLEDGE_NODE', 'SOURCE', 'QUIZ', 'EXPERIENCE', 'GUARDIAN_CARD', 'MEDIA');

-- CreateEnum
CREATE TYPE "ReviewDecision" AS ENUM ('APPROVE', 'REQUEST_CHANGES', 'REJECT');

-- CreateEnum
CREATE TYPE "PublicationChannel" AS ENUM ('WEB', 'GUARDIAN', 'GAMEPLAY', 'ADMIN_PREVIEW');

-- CreateEnum
CREATE TYPE "AuditAction" AS ENUM ('CREATE', 'UPDATE', 'SUBMIT', 'START_REVIEW', 'APPROVE', 'REQUEST_CHANGES', 'REJECT', 'SCHEDULE', 'PUBLISH', 'UNPUBLISH', 'ARCHIVE');

-- CreateEnum
CREATE TYPE "ProgressionEventType" AS ENUM ('QUIZ_SUBMITTED', 'QUIZ_PASSED', 'FIRST_PASS_BONUS', 'MASTERY_UPDATED', 'BADGE_AWARDED', 'ADMIN_ADJUSTMENT');

-- CreateEnum
CREATE TYPE "ExtractionMethod" AS ENUM ('TEXT_LAYER', 'OCR', 'MANUAL_TRANSCRIPTION', 'AUDIO_TRANSCRIPTION', 'VIDEO_TRANSCRIPTION', 'METADATA_ONLY');

-- CreateEnum
CREATE TYPE "ExtractionReviewStatus" AS ENUM ('RAW', 'NEEDS_REVIEW', 'VERIFIED', 'REJECTED');

-- CreateTable
CREATE TABLE "KnowledgeNode" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "type" "NodeType" NOT NULL,
    "title" TEXT NOT NULL,
    "summary" TEXT,
    "status" "PublicationStatus" NOT NULL DEFAULT 'DRAFT',
    "locale" TEXT NOT NULL DEFAULT 'fr-CD',
    "metadata" JSONB,
    "sourceRevision" TEXT NOT NULL,
    "publishedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "KnowledgeNode_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "NodeAlias" (
    "id" TEXT NOT NULL,
    "nodeId" TEXT NOT NULL,
    "value" TEXT NOT NULL,
    "locale" TEXT NOT NULL DEFAULT 'fr-CD',
    "kind" TEXT,

    CONSTRAINT "NodeAlias_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PersonProfile" (
    "nodeId" TEXT NOT NULL,
    "birthDate" DATE,
    "birthYearStart" INTEGER,
    "birthYearEnd" INTEGER,
    "deathDate" DATE,
    "deathYearStart" INTEGER,
    "deathYearEnd" INTEGER,
    "genderNote" TEXT,

    CONSTRAINT "PersonProfile_pkey" PRIMARY KEY ("nodeId")
);

-- CreateTable
CREATE TABLE "PlaceProfile" (
    "nodeId" TEXT NOT NULL,
    "countryCode" CHAR(2),
    "latitude" DECIMAL(9,6),
    "longitude" DECIMAL(9,6),
    "geometryRef" TEXT,

    CONSTRAINT "PlaceProfile_pkey" PRIMARY KEY ("nodeId")
);

-- CreateTable
CREATE TABLE "EventProfile" (
    "nodeId" TEXT NOT NULL,
    "startDate" DATE,
    "endDate" DATE,
    "startYear" INTEGER,
    "endYear" INTEGER,
    "datePrecision" TEXT,

    CONSTRAINT "EventProfile_pkey" PRIMARY KEY ("nodeId")
);

-- CreateTable
CREATE TABLE "OrganizationProfile" (
    "nodeId" TEXT NOT NULL,
    "foundedYear" INTEGER,
    "endedYear" INTEGER,

    CONSTRAINT "OrganizationProfile_pkey" PRIMARY KEY ("nodeId")
);

-- CreateTable
CREATE TABLE "HeritageProfile" (
    "nodeId" TEXT NOT NULL,
    "tangible" BOOLEAN NOT NULL,
    "rightsStatus" "RightsStatus" NOT NULL DEFAULT 'UNKNOWN',
    "collection" TEXT,
    "inventoryRef" TEXT,

    CONSTRAINT "HeritageProfile_pkey" PRIMARY KEY ("nodeId")
);

-- CreateTable
CREATE TABLE "LanguageProfile" (
    "nodeId" TEXT NOT NULL,
    "iso6393" CHAR(3),
    "glottocode" TEXT,

    CONSTRAINT "LanguageProfile_pkey" PRIMARY KEY ("nodeId")
);

-- CreateTable
CREATE TABLE "ContentBlock" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "nodeId" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "locale" TEXT NOT NULL DEFAULT 'fr-CD',
    "status" "PublicationStatus" NOT NULL DEFAULT 'DRAFT',
    "normalizedHash" TEXT NOT NULL,

    CONSTRAINT "ContentBlock_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Claim" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "nodeId" TEXT NOT NULL,
    "kind" "ClaimKind" NOT NULL,
    "text" TEXT NOT NULL,
    "confidence" "Confidence" NOT NULL,
    "status" "PublicationStatus" NOT NULL DEFAULT 'DRAFT',
    "validFromYear" INTEGER,
    "validToYear" INTEGER,
    "reviewNote" TEXT,
    "sourceRevision" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Claim_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Source" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "type" "SourceType" NOT NULL,
    "title" TEXT NOT NULL,
    "creators" TEXT[],
    "publisher" TEXT,
    "publishedYear" INTEGER,
    "publishedDate" DATE,
    "language" TEXT,
    "isbn" TEXT,
    "canonicalUrl" TEXT,
    "archiveRef" TEXT,
    "status" "SourceStatus" NOT NULL,
    "reliabilityNote" TEXT,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Source_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SourceAsset" (
    "id" TEXT NOT NULL,
    "sourceId" TEXT NOT NULL,
    "sha256" CHAR(64) NOT NULL,
    "originalName" TEXT NOT NULL,
    "mediaType" TEXT NOT NULL,
    "byteSize" BIGINT NOT NULL,
    "pageCount" INTEGER,
    "durationMs" BIGINT,
    "localRef" TEXT,
    "storageKey" TEXT,
    "rightsStatus" "RightsStatus" NOT NULL DEFAULT 'UNKNOWN',
    "isDuplicate" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "SourceAsset_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ClaimCitation" (
    "id" TEXT NOT NULL,
    "claimId" TEXT NOT NULL,
    "sourceId" TEXT NOT NULL,
    "locator" TEXT NOT NULL,
    "pageStart" INTEGER,
    "pageEnd" INTEGER,
    "section" TEXT,
    "note" TEXT,
    "fragmentId" TEXT,

    CONSTRAINT "ClaimCitation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExtractionRun" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "sourceAssetId" TEXT NOT NULL,
    "method" "ExtractionMethod" NOT NULL,
    "toolName" TEXT,
    "toolVersion" TEXT,
    "status" "IngestionStatus" NOT NULL DEFAULT 'RUNNING',
    "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "finishedAt" TIMESTAMP(3),
    "metadata" JSONB,
    "errorMessage" TEXT,

    CONSTRAINT "ExtractionRun_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExtractedFragment" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "extractionRunId" TEXT NOT NULL,
    "sourceId" TEXT NOT NULL,
    "locator" TEXT NOT NULL,
    "pageStart" INTEGER,
    "pageEnd" INTEGER,
    "startMs" BIGINT,
    "endMs" BIGINT,
    "excerpt" TEXT,
    "researchNote" TEXT,
    "language" TEXT,
    "checksum" CHAR(64) NOT NULL,
    "status" "ExtractionReviewStatus" NOT NULL DEFAULT 'RAW',
    "reviewedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ExtractedFragment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Relation" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "sourceNodeId" TEXT NOT NULL,
    "targetNodeId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "label" TEXT,
    "confidence" "Confidence" NOT NULL,
    "status" "PublicationStatus" NOT NULL DEFAULT 'DRAFT',
    "validFromYear" INTEGER,
    "validToYear" INTEGER,
    "sourceRevision" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Relation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RelationCitation" (
    "id" TEXT NOT NULL,
    "relationId" TEXT NOT NULL,
    "sourceId" TEXT NOT NULL,
    "locator" TEXT NOT NULL,
    "note" TEXT,

    CONSTRAINT "RelationCitation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "GuardianCard" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "nodeId" TEXT NOT NULL,
    "locale" TEXT NOT NULL DEFAULT 'fr-CD',
    "questionHints" TEXT[],
    "answerGuidance" TEXT NOT NULL,
    "cautions" TEXT[],
    "displayMode" TEXT NOT NULL DEFAULT 'EXPLANATORY',
    "displayOrder" TEXT[],
    "showSources" BOOLEAN NOT NULL DEFAULT true,
    "showConfidence" BOOLEAN NOT NULL DEFAULT true,
    "showContradictions" BOOLEAN NOT NULL DEFAULT true,
    "fallbackMessage" TEXT NOT NULL,
    "status" "PublicationStatus" NOT NULL DEFAULT 'DRAFT',
    "sourceRevision" TEXT NOT NULL,
    "publishedAt" TIMESTAMP(3),

    CONSTRAINT "GuardianCard_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "GuardianClaim" (
    "guardianCardId" TEXT NOT NULL,
    "claimId" TEXT NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "GuardianClaim_pkey" PRIMARY KEY ("guardianCardId","claimId")
);

-- CreateTable
CREATE TABLE "Experience" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "nodeId" TEXT NOT NULL,
    "type" "ExperienceType" NOT NULL,
    "title" TEXT NOT NULL,
    "locale" TEXT NOT NULL DEFAULT 'fr-CD',
    "status" "PublicationStatus" NOT NULL DEFAULT 'DRAFT',
    "config" JSONB NOT NULL,

    CONSTRAINT "Experience_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Quiz" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "subjectNodeId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "locale" TEXT NOT NULL DEFAULT 'fr-CD',
    "status" "PublicationStatus" NOT NULL DEFAULT 'DRAFT',
    "passingScorePercent" INTEGER NOT NULL,
    "baseXp" INTEGER NOT NULL DEFAULT 0,
    "firstPassBonusXp" INTEGER NOT NULL DEFAULT 0,
    "maxRepeatXp" INTEGER NOT NULL DEFAULT 0,
    "masteryTags" TEXT[],
    "version" INTEGER NOT NULL DEFAULT 1,
    "sourceRevision" TEXT NOT NULL,
    "publishedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Quiz_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuizQuestion" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "quizId" TEXT NOT NULL,
    "type" "QuizQuestionType" NOT NULL,
    "prompt" TEXT NOT NULL,
    "explanation" TEXT NOT NULL,
    "difficulty" INTEGER NOT NULL,
    "points" INTEGER NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "QuizQuestion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuizOption" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "questionId" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "isCorrect" BOOLEAN NOT NULL,
    "feedback" TEXT NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "QuizOption_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuizQuestionClaim" (
    "questionId" TEXT NOT NULL,
    "claimId" TEXT NOT NULL,

    CONSTRAINT "QuizQuestionClaim_pkey" PRIMARY KEY ("questionId","claimId")
);

-- CreateTable
CREATE TABLE "PlayerProfile" (
    "id" TEXT NOT NULL,
    "externalUserId" TEXT NOT NULL,
    "totalXp" INTEGER NOT NULL DEFAULT 0,
    "level" INTEGER NOT NULL DEFAULT 1,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "lastActivityAt" TIMESTAMP(3),

    CONSTRAINT "PlayerProfile_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuizAttempt" (
    "id" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "playerId" TEXT NOT NULL,
    "quizId" TEXT NOT NULL,
    "quizVersion" INTEGER NOT NULL,
    "status" "QuizAttemptStatus" NOT NULL DEFAULT 'STARTED',
    "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "submittedAt" TIMESTAMP(3),
    "scorePoints" INTEGER,
    "maxPoints" INTEGER,
    "scorePercent" DECIMAL(5,2),
    "passed" BOOLEAN,
    "earnedXp" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "QuizAttempt_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuizResponse" (
    "id" TEXT NOT NULL,
    "attemptId" TEXT NOT NULL,
    "questionId" TEXT NOT NULL,
    "isCorrect" BOOLEAN,
    "awardedPoints" INTEGER,
    "answeredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "QuizResponse_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuizResponseOption" (
    "responseId" TEXT NOT NULL,
    "optionId" TEXT NOT NULL,

    CONSTRAINT "QuizResponseOption_pkey" PRIMARY KEY ("responseId","optionId")
);

-- CreateTable
CREATE TABLE "PlayerTopicProgress" (
    "playerId" TEXT NOT NULL,
    "nodeId" TEXT NOT NULL,
    "masteryPercent" DECIMAL(5,2) NOT NULL DEFAULT 0,
    "attemptsCount" INTEGER NOT NULL DEFAULT 0,
    "passedQuizzes" INTEGER NOT NULL DEFAULT 0,
    "earnedXp" INTEGER NOT NULL DEFAULT 0,
    "lastActivityAt" TIMESTAMP(3),

    CONSTRAINT "PlayerTopicProgress_pkey" PRIMARY KEY ("playerId","nodeId")
);

-- CreateTable
CREATE TABLE "ProgressionEvent" (
    "id" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "playerId" TEXT NOT NULL,
    "attemptId" TEXT,
    "type" "ProgressionEventType" NOT NULL,
    "xpDelta" INTEGER NOT NULL DEFAULT 0,
    "reason" TEXT NOT NULL,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ProgressionEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "BadgeDefinition" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "criteria" JSONB NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "BadgeDefinition_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PlayerAchievement" (
    "playerId" TEXT NOT NULL,
    "badgeId" TEXT NOT NULL,
    "awardedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "metadata" JSONB,

    CONSTRAINT "PlayerAchievement_pkey" PRIMARY KEY ("playerId","badgeId")
);

-- CreateTable
CREATE TABLE "AdminIdentity" (
    "id" TEXT NOT NULL,
    "externalSubject" TEXT NOT NULL,
    "displayName" TEXT,
    "roles" TEXT[],
    "active" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AdminIdentity_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EditorialItem" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "contentType" "EditorialContentType" NOT NULL,
    "targetExternalId" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "locale" TEXT NOT NULL DEFAULT 'fr-CD',
    "latestVersion" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EditorialItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ContentRevision" (
    "id" TEXT NOT NULL,
    "externalId" TEXT NOT NULL,
    "itemId" TEXT NOT NULL,
    "version" INTEGER NOT NULL,
    "origin" "RevisionOrigin" NOT NULL,
    "status" "WorkflowStatus" NOT NULL DEFAULT 'DRAFT',
    "schemaVersion" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "checksum" CHAR(64) NOT NULL,
    "sourceRevision" TEXT,
    "createdById" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "submittedAt" TIMESTAMP(3),
    "approvedAt" TIMESTAMP(3),

    CONSTRAINT "ContentRevision_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EditorialReview" (
    "id" TEXT NOT NULL,
    "revisionId" TEXT NOT NULL,
    "reviewerId" TEXT NOT NULL,
    "decision" "ReviewDecision" NOT NULL,
    "comment" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "EditorialReview_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PublicationTarget" (
    "itemId" TEXT NOT NULL,
    "channel" "PublicationChannel" NOT NULL,
    "revisionId" TEXT NOT NULL,
    "publishedById" TEXT NOT NULL,
    "publishedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "scheduledFor" TIMESTAMP(3),

    CONSTRAINT "PublicationTarget_pkey" PRIMARY KEY ("itemId","channel")
);

-- CreateTable
CREATE TABLE "AdminAuditEvent" (
    "id" TEXT NOT NULL,
    "actorId" TEXT,
    "action" "AuditAction" NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" TEXT NOT NULL,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AdminAuditEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ContentEmbedding" (
    "id" TEXT NOT NULL,
    "nodeId" TEXT,
    "contentBlockId" TEXT,
    "model" TEXT NOT NULL,
    "dimensions" INTEGER NOT NULL,
    "normalizedHash" TEXT NOT NULL,
    "embedding" vector(1536),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ContentEmbedding_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "IngestionRun" (
    "id" TEXT NOT NULL,
    "sourceRevision" TEXT NOT NULL,
    "schemaVersion" TEXT NOT NULL,
    "status" "IngestionStatus" NOT NULL DEFAULT 'RUNNING',
    "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "finishedAt" TIMESTAMP(3),
    "stats" JSONB,
    "errorMessage" TEXT,

    CONSTRAINT "IngestionRun_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "KnowledgeNode_externalId_key" ON "KnowledgeNode"("externalId");

-- CreateIndex
CREATE UNIQUE INDEX "KnowledgeNode_slug_key" ON "KnowledgeNode"("slug");

-- CreateIndex
CREATE INDEX "KnowledgeNode_type_status_idx" ON "KnowledgeNode"("type", "status");

-- CreateIndex
CREATE INDEX "KnowledgeNode_status_publishedAt_idx" ON "KnowledgeNode"("status", "publishedAt");

-- CreateIndex
CREATE INDEX "NodeAlias_value_idx" ON "NodeAlias"("value");

-- CreateIndex
CREATE UNIQUE INDEX "NodeAlias_nodeId_value_locale_key" ON "NodeAlias"("nodeId", "value", "locale");

-- CreateIndex
CREATE UNIQUE INDEX "ContentBlock_externalId_key" ON "ContentBlock"("externalId");

-- CreateIndex
CREATE INDEX "ContentBlock_nodeId_status_order_idx" ON "ContentBlock"("nodeId", "status", "order");

-- CreateIndex
CREATE UNIQUE INDEX "ContentBlock_nodeId_key_locale_key" ON "ContentBlock"("nodeId", "key", "locale");

-- CreateIndex
CREATE UNIQUE INDEX "Claim_externalId_key" ON "Claim"("externalId");

-- CreateIndex
CREATE INDEX "Claim_nodeId_status_idx" ON "Claim"("nodeId", "status");

-- CreateIndex
CREATE INDEX "Claim_kind_confidence_status_idx" ON "Claim"("kind", "confidence", "status");

-- CreateIndex
CREATE UNIQUE INDEX "Source_externalId_key" ON "Source"("externalId");

-- CreateIndex
CREATE INDEX "Source_type_status_idx" ON "Source"("type", "status");

-- CreateIndex
CREATE INDEX "Source_publishedYear_idx" ON "Source"("publishedYear");

-- CreateIndex
CREATE INDEX "SourceAsset_sourceId_idx" ON "SourceAsset"("sourceId");

-- CreateIndex
CREATE INDEX "SourceAsset_sha256_idx" ON "SourceAsset"("sha256");

-- CreateIndex
CREATE INDEX "ClaimCitation_sourceId_idx" ON "ClaimCitation"("sourceId");

-- CreateIndex
CREATE INDEX "ClaimCitation_fragmentId_idx" ON "ClaimCitation"("fragmentId");

-- CreateIndex
CREATE UNIQUE INDEX "ClaimCitation_claimId_sourceId_locator_key" ON "ClaimCitation"("claimId", "sourceId", "locator");

-- CreateIndex
CREATE UNIQUE INDEX "ExtractionRun_externalId_key" ON "ExtractionRun"("externalId");

-- CreateIndex
CREATE INDEX "ExtractionRun_sourceAssetId_status_idx" ON "ExtractionRun"("sourceAssetId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "ExtractedFragment_externalId_key" ON "ExtractedFragment"("externalId");

-- CreateIndex
CREATE INDEX "ExtractedFragment_sourceId_status_idx" ON "ExtractedFragment"("sourceId", "status");

-- CreateIndex
CREATE INDEX "ExtractedFragment_pageStart_pageEnd_idx" ON "ExtractedFragment"("pageStart", "pageEnd");

-- CreateIndex
CREATE UNIQUE INDEX "ExtractedFragment_extractionRunId_locator_checksum_key" ON "ExtractedFragment"("extractionRunId", "locator", "checksum");

-- CreateIndex
CREATE UNIQUE INDEX "Relation_externalId_key" ON "Relation"("externalId");

-- CreateIndex
CREATE INDEX "Relation_sourceNodeId_type_status_idx" ON "Relation"("sourceNodeId", "type", "status");

-- CreateIndex
CREATE INDEX "Relation_targetNodeId_type_status_idx" ON "Relation"("targetNodeId", "type", "status");

-- CreateIndex
CREATE UNIQUE INDEX "Relation_sourceNodeId_type_targetNodeId_validFromYear_key" ON "Relation"("sourceNodeId", "type", "targetNodeId", "validFromYear");

-- CreateIndex
CREATE INDEX "RelationCitation_sourceId_idx" ON "RelationCitation"("sourceId");

-- CreateIndex
CREATE UNIQUE INDEX "RelationCitation_relationId_sourceId_locator_key" ON "RelationCitation"("relationId", "sourceId", "locator");

-- CreateIndex
CREATE UNIQUE INDEX "GuardianCard_externalId_key" ON "GuardianCard"("externalId");

-- CreateIndex
CREATE INDEX "GuardianCard_nodeId_status_idx" ON "GuardianCard"("nodeId", "status");

-- CreateIndex
CREATE INDEX "GuardianClaim_claimId_idx" ON "GuardianClaim"("claimId");

-- CreateIndex
CREATE UNIQUE INDEX "Experience_externalId_key" ON "Experience"("externalId");

-- CreateIndex
CREATE INDEX "Experience_nodeId_type_status_idx" ON "Experience"("nodeId", "type", "status");

-- CreateIndex
CREATE UNIQUE INDEX "Quiz_externalId_key" ON "Quiz"("externalId");

-- CreateIndex
CREATE UNIQUE INDEX "Quiz_slug_key" ON "Quiz"("slug");

-- CreateIndex
CREATE INDEX "Quiz_subjectNodeId_status_idx" ON "Quiz"("subjectNodeId", "status");

-- CreateIndex
CREATE INDEX "Quiz_status_publishedAt_idx" ON "Quiz"("status", "publishedAt");

-- CreateIndex
CREATE UNIQUE INDEX "QuizQuestion_externalId_key" ON "QuizQuestion"("externalId");

-- CreateIndex
CREATE INDEX "QuizQuestion_quizId_idx" ON "QuizQuestion"("quizId");

-- CreateIndex
CREATE UNIQUE INDEX "QuizQuestion_quizId_order_key" ON "QuizQuestion"("quizId", "order");

-- CreateIndex
CREATE UNIQUE INDEX "QuizOption_externalId_key" ON "QuizOption"("externalId");

-- CreateIndex
CREATE INDEX "QuizOption_questionId_idx" ON "QuizOption"("questionId");

-- CreateIndex
CREATE UNIQUE INDEX "QuizOption_questionId_order_key" ON "QuizOption"("questionId", "order");

-- CreateIndex
CREATE INDEX "QuizQuestionClaim_claimId_idx" ON "QuizQuestionClaim"("claimId");

-- CreateIndex
CREATE UNIQUE INDEX "PlayerProfile_externalUserId_key" ON "PlayerProfile"("externalUserId");

-- CreateIndex
CREATE UNIQUE INDEX "QuizAttempt_idempotencyKey_key" ON "QuizAttempt"("idempotencyKey");

-- CreateIndex
CREATE INDEX "QuizAttempt_playerId_submittedAt_idx" ON "QuizAttempt"("playerId", "submittedAt");

-- CreateIndex
CREATE INDEX "QuizAttempt_quizId_status_idx" ON "QuizAttempt"("quizId", "status");

-- CreateIndex
CREATE INDEX "QuizResponse_questionId_idx" ON "QuizResponse"("questionId");

-- CreateIndex
CREATE UNIQUE INDEX "QuizResponse_attemptId_questionId_key" ON "QuizResponse"("attemptId", "questionId");

-- CreateIndex
CREATE INDEX "QuizResponseOption_optionId_idx" ON "QuizResponseOption"("optionId");

-- CreateIndex
CREATE INDEX "PlayerTopicProgress_nodeId_masteryPercent_idx" ON "PlayerTopicProgress"("nodeId", "masteryPercent");

-- CreateIndex
CREATE UNIQUE INDEX "ProgressionEvent_idempotencyKey_key" ON "ProgressionEvent"("idempotencyKey");

-- CreateIndex
CREATE INDEX "ProgressionEvent_playerId_createdAt_idx" ON "ProgressionEvent"("playerId", "createdAt");

-- CreateIndex
CREATE INDEX "ProgressionEvent_attemptId_idx" ON "ProgressionEvent"("attemptId");

-- CreateIndex
CREATE UNIQUE INDEX "BadgeDefinition_code_key" ON "BadgeDefinition"("code");

-- CreateIndex
CREATE INDEX "PlayerAchievement_badgeId_idx" ON "PlayerAchievement"("badgeId");

-- CreateIndex
CREATE UNIQUE INDEX "AdminIdentity_externalSubject_key" ON "AdminIdentity"("externalSubject");

-- CreateIndex
CREATE UNIQUE INDEX "EditorialItem_externalId_key" ON "EditorialItem"("externalId");

-- CreateIndex
CREATE INDEX "EditorialItem_contentType_updatedAt_idx" ON "EditorialItem"("contentType", "updatedAt");

-- CreateIndex
CREATE UNIQUE INDEX "EditorialItem_contentType_targetExternalId_locale_key" ON "EditorialItem"("contentType", "targetExternalId", "locale");

-- CreateIndex
CREATE UNIQUE INDEX "ContentRevision_externalId_key" ON "ContentRevision"("externalId");

-- CreateIndex
CREATE INDEX "ContentRevision_status_createdAt_idx" ON "ContentRevision"("status", "createdAt");

-- CreateIndex
CREATE INDEX "ContentRevision_createdById_idx" ON "ContentRevision"("createdById");

-- CreateIndex
CREATE UNIQUE INDEX "ContentRevision_itemId_version_key" ON "ContentRevision"("itemId", "version");

-- CreateIndex
CREATE INDEX "EditorialReview_revisionId_createdAt_idx" ON "EditorialReview"("revisionId", "createdAt");

-- CreateIndex
CREATE INDEX "EditorialReview_reviewerId_idx" ON "EditorialReview"("reviewerId");

-- CreateIndex
CREATE INDEX "PublicationTarget_revisionId_idx" ON "PublicationTarget"("revisionId");

-- CreateIndex
CREATE INDEX "PublicationTarget_publishedById_idx" ON "PublicationTarget"("publishedById");

-- CreateIndex
CREATE INDEX "PublicationTarget_channel_publishedAt_idx" ON "PublicationTarget"("channel", "publishedAt");

-- CreateIndex
CREATE INDEX "AdminAuditEvent_entityType_entityId_createdAt_idx" ON "AdminAuditEvent"("entityType", "entityId", "createdAt");

-- CreateIndex
CREATE INDEX "AdminAuditEvent_actorId_createdAt_idx" ON "AdminAuditEvent"("actorId", "createdAt");

-- CreateIndex
CREATE INDEX "ContentEmbedding_nodeId_idx" ON "ContentEmbedding"("nodeId");

-- CreateIndex
CREATE INDEX "ContentEmbedding_contentBlockId_idx" ON "ContentEmbedding"("contentBlockId");

-- CreateIndex
CREATE UNIQUE INDEX "ContentEmbedding_model_normalizedHash_key" ON "ContentEmbedding"("model", "normalizedHash");

-- CreateIndex
CREATE INDEX "IngestionRun_status_startedAt_idx" ON "IngestionRun"("status", "startedAt");

-- CreateIndex
CREATE UNIQUE INDEX "IngestionRun_sourceRevision_schemaVersion_key" ON "IngestionRun"("sourceRevision", "schemaVersion");

-- AddForeignKey
ALTER TABLE "NodeAlias" ADD CONSTRAINT "NodeAlias_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PersonProfile" ADD CONSTRAINT "PersonProfile_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlaceProfile" ADD CONSTRAINT "PlaceProfile_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EventProfile" ADD CONSTRAINT "EventProfile_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "OrganizationProfile" ADD CONSTRAINT "OrganizationProfile_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeritageProfile" ADD CONSTRAINT "HeritageProfile_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LanguageProfile" ADD CONSTRAINT "LanguageProfile_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ContentBlock" ADD CONSTRAINT "ContentBlock_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Claim" ADD CONSTRAINT "Claim_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SourceAsset" ADD CONSTRAINT "SourceAsset_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "Source"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClaimCitation" ADD CONSTRAINT "ClaimCitation_claimId_fkey" FOREIGN KEY ("claimId") REFERENCES "Claim"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClaimCitation" ADD CONSTRAINT "ClaimCitation_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "Source"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClaimCitation" ADD CONSTRAINT "ClaimCitation_fragmentId_fkey" FOREIGN KEY ("fragmentId") REFERENCES "ExtractedFragment"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExtractionRun" ADD CONSTRAINT "ExtractionRun_sourceAssetId_fkey" FOREIGN KEY ("sourceAssetId") REFERENCES "SourceAsset"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExtractedFragment" ADD CONSTRAINT "ExtractedFragment_extractionRunId_fkey" FOREIGN KEY ("extractionRunId") REFERENCES "ExtractionRun"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExtractedFragment" ADD CONSTRAINT "ExtractedFragment_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "Source"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Relation" ADD CONSTRAINT "Relation_sourceNodeId_fkey" FOREIGN KEY ("sourceNodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Relation" ADD CONSTRAINT "Relation_targetNodeId_fkey" FOREIGN KEY ("targetNodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RelationCitation" ADD CONSTRAINT "RelationCitation_relationId_fkey" FOREIGN KEY ("relationId") REFERENCES "Relation"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RelationCitation" ADD CONSTRAINT "RelationCitation_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "Source"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "GuardianCard" ADD CONSTRAINT "GuardianCard_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "GuardianClaim" ADD CONSTRAINT "GuardianClaim_guardianCardId_fkey" FOREIGN KEY ("guardianCardId") REFERENCES "GuardianCard"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "GuardianClaim" ADD CONSTRAINT "GuardianClaim_claimId_fkey" FOREIGN KEY ("claimId") REFERENCES "Claim"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Experience" ADD CONSTRAINT "Experience_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Quiz" ADD CONSTRAINT "Quiz_subjectNodeId_fkey" FOREIGN KEY ("subjectNodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizQuestion" ADD CONSTRAINT "QuizQuestion_quizId_fkey" FOREIGN KEY ("quizId") REFERENCES "Quiz"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizOption" ADD CONSTRAINT "QuizOption_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "QuizQuestion"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizQuestionClaim" ADD CONSTRAINT "QuizQuestionClaim_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "QuizQuestion"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizQuestionClaim" ADD CONSTRAINT "QuizQuestionClaim_claimId_fkey" FOREIGN KEY ("claimId") REFERENCES "Claim"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizAttempt" ADD CONSTRAINT "QuizAttempt_playerId_fkey" FOREIGN KEY ("playerId") REFERENCES "PlayerProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizAttempt" ADD CONSTRAINT "QuizAttempt_quizId_fkey" FOREIGN KEY ("quizId") REFERENCES "Quiz"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizResponse" ADD CONSTRAINT "QuizResponse_attemptId_fkey" FOREIGN KEY ("attemptId") REFERENCES "QuizAttempt"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizResponse" ADD CONSTRAINT "QuizResponse_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "QuizQuestion"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizResponseOption" ADD CONSTRAINT "QuizResponseOption_responseId_fkey" FOREIGN KEY ("responseId") REFERENCES "QuizResponse"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuizResponseOption" ADD CONSTRAINT "QuizResponseOption_optionId_fkey" FOREIGN KEY ("optionId") REFERENCES "QuizOption"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlayerTopicProgress" ADD CONSTRAINT "PlayerTopicProgress_playerId_fkey" FOREIGN KEY ("playerId") REFERENCES "PlayerProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlayerTopicProgress" ADD CONSTRAINT "PlayerTopicProgress_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProgressionEvent" ADD CONSTRAINT "ProgressionEvent_playerId_fkey" FOREIGN KEY ("playerId") REFERENCES "PlayerProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProgressionEvent" ADD CONSTRAINT "ProgressionEvent_attemptId_fkey" FOREIGN KEY ("attemptId") REFERENCES "QuizAttempt"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlayerAchievement" ADD CONSTRAINT "PlayerAchievement_playerId_fkey" FOREIGN KEY ("playerId") REFERENCES "PlayerProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlayerAchievement" ADD CONSTRAINT "PlayerAchievement_badgeId_fkey" FOREIGN KEY ("badgeId") REFERENCES "BadgeDefinition"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ContentRevision" ADD CONSTRAINT "ContentRevision_itemId_fkey" FOREIGN KEY ("itemId") REFERENCES "EditorialItem"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ContentRevision" ADD CONSTRAINT "ContentRevision_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "AdminIdentity"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EditorialReview" ADD CONSTRAINT "EditorialReview_revisionId_fkey" FOREIGN KEY ("revisionId") REFERENCES "ContentRevision"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EditorialReview" ADD CONSTRAINT "EditorialReview_reviewerId_fkey" FOREIGN KEY ("reviewerId") REFERENCES "AdminIdentity"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PublicationTarget" ADD CONSTRAINT "PublicationTarget_itemId_fkey" FOREIGN KEY ("itemId") REFERENCES "EditorialItem"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PublicationTarget" ADD CONSTRAINT "PublicationTarget_revisionId_fkey" FOREIGN KEY ("revisionId") REFERENCES "ContentRevision"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PublicationTarget" ADD CONSTRAINT "PublicationTarget_publishedById_fkey" FOREIGN KEY ("publishedById") REFERENCES "AdminIdentity"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AdminAuditEvent" ADD CONSTRAINT "AdminAuditEvent_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES "AdminIdentity"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ContentEmbedding" ADD CONSTRAINT "ContentEmbedding_nodeId_fkey" FOREIGN KEY ("nodeId") REFERENCES "KnowledgeNode"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ContentEmbedding" ADD CONSTRAINT "ContentEmbedding_contentBlockId_fkey" FOREIGN KEY ("contentBlockId") REFERENCES "ContentBlock"("id") ON DELETE CASCADE ON UPDATE CASCADE;
