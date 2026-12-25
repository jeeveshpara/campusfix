BEGIN;

--
-- ACTION ALTER TABLE
--
DROP INDEX "campus_department_code_idx";
ALTER TABLE "campus_department" ADD COLUMN "organizationId" bigint;
CREATE UNIQUE INDEX "campus_department_org_code_idx" ON "campus_department" USING btree ("organizationId", "code");
--
-- ACTION ALTER TABLE
--
ALTER TABLE "campus_issue" ADD COLUMN "organizationId" bigint;
CREATE INDEX "campus_issue_org_idx" ON "campus_issue" USING btree ("organizationId");
--
-- ACTION CREATE TABLE
--
CREATE TABLE "organization" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "slug" text NOT NULL,
    "allowedEmailDomains" text,
    "requireDomainMatch" boolean NOT NULL,
    "autoVerifyAllowedDomains" boolean NOT NULL,
    "categoriesJson" text,
    "buildingsJson" text,
    "adminEmailsJson" text,
    "primaryColorHex" text,
    "isActive" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "organization_slug_idx" ON "organization" USING btree ("slug");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "organization_member" (
    "id" bigserial PRIMARY KEY,
    "organizationId" bigint NOT NULL,
    "authUserId" uuid NOT NULL,
    "role" text NOT NULL,
    "departmentId" bigint,
    "joinedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "org_member_org_user_idx" ON "organization_member" USING btree ("organizationId", "authUserId");
CREATE INDEX "org_member_user_idx" ON "organization_member" USING btree ("authUserId");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "role_audit_log" DROP CONSTRAINT IF EXISTS "role_audit_log_fk_0";
ALTER TABLE "role_audit_log" DROP CONSTRAINT IF EXISTS "role_audit_log_fk_1";
ALTER TABLE "role_audit_log" ADD COLUMN "organizationId" bigint;
CREATE INDEX "role_audit_log_org_idx" ON "role_audit_log" USING btree ("organizationId");
--
-- ACTION ALTER TABLE
--
DROP INDEX "sla_policy_cat_prio_idx";
ALTER TABLE "sla_policy" ADD COLUMN "organizationId" bigint;
CREATE UNIQUE INDEX "sla_policy_org_cat_prio_idx" ON "sla_policy" USING btree ("organizationId", "category", "priority");
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "campus_department"
    ADD CONSTRAINT "campus_department_fk_0"
    FOREIGN KEY("organizationId")
    REFERENCES "organization"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "campus_issue"
    ADD CONSTRAINT "campus_issue_fk_4"
    FOREIGN KEY("organizationId")
    REFERENCES "organization"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "organization_member"
    ADD CONSTRAINT "organization_member_fk_0"
    FOREIGN KEY("organizationId")
    REFERENCES "organization"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "organization_member"
    ADD CONSTRAINT "organization_member_fk_1"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "organization_member"
    ADD CONSTRAINT "organization_member_fk_2"
    FOREIGN KEY("departmentId")
    REFERENCES "campus_department"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "role_audit_log"
    ADD CONSTRAINT "role_audit_log_fk_2"
    FOREIGN KEY("targetUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "role_audit_log"
    ADD CONSTRAINT "role_audit_log_fk_0"
    FOREIGN KEY("organizationId")
    REFERENCES "organization"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "role_audit_log"
    ADD CONSTRAINT "role_audit_log_fk_1"
    FOREIGN KEY("actorUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "sla_policy"
    ADD CONSTRAINT "sla_policy_fk_0"
    FOREIGN KEY("organizationId")
    REFERENCES "organization"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR campusfix
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campusfix', '20261225191749014-m11-multi-tenancy-organizations', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225191749014-m11-multi-tenancy-organizations', "timestamp" = now();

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
