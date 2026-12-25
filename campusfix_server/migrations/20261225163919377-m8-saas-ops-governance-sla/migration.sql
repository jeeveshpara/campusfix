BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "campus_department" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "name" text NOT NULL,
    "description" text,
    "defaultCategories" text NOT NULL,
    "isActive" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "campus_department_code_idx" ON "campus_department" USING btree ("code");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "campus_issue" ADD COLUMN "priority" text;
ALTER TABLE "campus_issue" ADD COLUMN "departmentId" bigint;
ALTER TABLE "campus_issue" ADD COLUMN "firstResponseAt" timestamp without time zone;
ALTER TABLE "campus_issue" ADD COLUMN "responseDueAt" timestamp without time zone;
ALTER TABLE "campus_issue" ADD COLUMN "resolutionDueAt" timestamp without time zone;
ALTER TABLE "campus_issue" ADD COLUMN "slaBreached" boolean;
ALTER TABLE "campus_issue" ADD COLUMN "escalatedAt" timestamp without time zone;
ALTER TABLE "campus_issue" ADD COLUMN "upvoteCount" bigint;
ALTER TABLE "campus_issue" ADD COLUMN "satisfactionRating" bigint;
ALTER TABLE "campus_issue" ADD COLUMN "feedbackComment" text;
ALTER TABLE "campus_issue" ADD COLUMN "ratedAt" timestamp without time zone;
CREATE INDEX "campus_issue_priority_idx" ON "campus_issue" USING btree ("priority");
CREATE INDEX "campus_issue_department_idx" ON "campus_issue" USING btree ("departmentId");
CREATE INDEX "campus_issue_sla_breached_idx" ON "campus_issue" USING btree ("slaBreached");
--
-- ACTION CREATE TABLE
--
CREATE TABLE "campus_user_metadata" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "departmentId" bigint,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "campus_user_metadata_auth_user_idx" ON "campus_user_metadata" USING btree ("authUserId");
CREATE INDEX "campus_user_metadata_dept_idx" ON "campus_user_metadata" USING btree ("departmentId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "issue_upvote" (
    "id" bigserial PRIMARY KEY,
    "issueId" bigint NOT NULL,
    "userId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "issue_upvote_issue_user_idx" ON "issue_upvote" USING btree ("issueId", "userId");
CREATE INDEX "issue_upvote_issue_idx" ON "issue_upvote" USING btree ("issueId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "role_audit_log" (
    "id" bigserial PRIMARY KEY,
    "actorUserId" uuid,
    "actorDisplayName" text NOT NULL,
    "targetUserId" uuid,
    "targetDisplayName" text NOT NULL,
    "action" text NOT NULL,
    "previousValue" text,
    "newValue" text,
    "reason" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "role_audit_log_created_idx" ON "role_audit_log" USING btree ("createdAt");
CREATE INDEX "role_audit_log_target_idx" ON "role_audit_log" USING btree ("targetUserId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "sla_policy" (
    "id" bigserial PRIMARY KEY,
    "category" text NOT NULL,
    "priority" text NOT NULL,
    "firstResponseMinutes" bigint NOT NULL,
    "resolutionMinutes" bigint NOT NULL,
    "escalateUnassignedMinutes" bigint NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "sla_policy_cat_prio_idx" ON "sla_policy" USING btree ("category", "priority");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "campus_issue"
    ADD CONSTRAINT "campus_issue_fk_3"
    FOREIGN KEY("departmentId")
    REFERENCES "campus_department"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "campus_user_metadata"
    ADD CONSTRAINT "campus_user_metadata_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "campus_user_metadata"
    ADD CONSTRAINT "campus_user_metadata_fk_1"
    FOREIGN KEY("departmentId")
    REFERENCES "campus_department"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "issue_upvote"
    ADD CONSTRAINT "issue_upvote_fk_0"
    FOREIGN KEY("issueId")
    REFERENCES "campus_issue"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "issue_upvote"
    ADD CONSTRAINT "issue_upvote_fk_1"
    FOREIGN KEY("userId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "role_audit_log"
    ADD CONSTRAINT "role_audit_log_fk_0"
    FOREIGN KEY("actorUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "role_audit_log"
    ADD CONSTRAINT "role_audit_log_fk_1"
    FOREIGN KEY("targetUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campusfix
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campusfix', '20261225163919377-m8-saas-ops-governance-sla', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225163919377-m8-saas-ops-governance-sla', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
