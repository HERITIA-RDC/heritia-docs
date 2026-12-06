ALTER TABLE "Quiz"
  ADD CONSTRAINT "Quiz_passingScorePercent_range" CHECK ("passingScorePercent" BETWEEN 0 AND 100),
  ADD CONSTRAINT "Quiz_xp_nonnegative" CHECK ("baseXp" >= 0 AND "firstPassBonusXp" >= 0 AND "maxRepeatXp" >= 0),
  ADD CONSTRAINT "Quiz_version_positive" CHECK ("version" >= 1);

ALTER TABLE "QuizQuestion"
  ADD CONSTRAINT "QuizQuestion_difficulty_range" CHECK ("difficulty" BETWEEN 1 AND 5),
  ADD CONSTRAINT "QuizQuestion_points_positive" CHECK ("points" > 0),
  ADD CONSTRAINT "QuizQuestion_order_positive" CHECK ("order" > 0);

ALTER TABLE "QuizOption"
  ADD CONSTRAINT "QuizOption_order_positive" CHECK ("order" > 0);

ALTER TABLE "PlayerProfile"
  ADD CONSTRAINT "PlayerProfile_progress_nonnegative" CHECK ("totalXp" >= 0 AND "level" >= 1);

ALTER TABLE "QuizAttempt"
  ADD CONSTRAINT "QuizAttempt_scorePercent_range" CHECK ("scorePercent" IS NULL OR "scorePercent" BETWEEN 0 AND 100),
  ADD CONSTRAINT "QuizAttempt_scores_nonnegative" CHECK (("scorePoints" IS NULL OR "scorePoints" >= 0) AND ("maxPoints" IS NULL OR "maxPoints" >= 0) AND "earnedXp" >= 0),
  ADD CONSTRAINT "QuizAttempt_version_positive" CHECK ("quizVersion" >= 1);

ALTER TABLE "PlayerTopicProgress"
  ADD CONSTRAINT "PlayerTopicProgress_mastery_range" CHECK ("masteryPercent" BETWEEN 0 AND 100),
  ADD CONSTRAINT "PlayerTopicProgress_counts_nonnegative" CHECK ("attemptsCount" >= 0 AND "passedQuizzes" >= 0 AND "earnedXp" >= 0);

ALTER TABLE "ContentRevision"
  ADD CONSTRAINT "ContentRevision_version_positive" CHECK ("version" >= 1),
  ADD CONSTRAINT "ContentRevision_checksum_sha256" CHECK ("checksum" ~ '^[a-f0-9]{64}$');

ALTER TABLE "SourceAsset"
  ADD CONSTRAINT "SourceAsset_sizes_nonnegative" CHECK ("byteSize" >= 0 AND ("pageCount" IS NULL OR "pageCount" >= 0) AND ("durationMs" IS NULL OR "durationMs" >= 0));

ALTER TABLE "ExtractedFragment"
  ADD CONSTRAINT "ExtractedFragment_checksum_sha256" CHECK ("checksum" ~ '^[a-f0-9]{64}$'),
  ADD CONSTRAINT "ExtractedFragment_pages_valid" CHECK (("pageStart" IS NULL OR "pageStart" >= 1) AND ("pageEnd" IS NULL OR "pageEnd" >= "pageStart")),
  ADD CONSTRAINT "ExtractedFragment_times_valid" CHECK (("startMs" IS NULL OR "startMs" >= 0) AND ("endMs" IS NULL OR "endMs" >= "startMs")),
  ADD CONSTRAINT "ExtractedFragment_has_content" CHECK ("excerpt" IS NOT NULL OR "researchNote" IS NOT NULL);
