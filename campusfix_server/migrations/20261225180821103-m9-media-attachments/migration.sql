BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "issue_attachment" (
    "id" bigserial PRIMARY KEY,
    "issueId" bigint NOT NULL,
    "uploaderId" uuid,
    "uploaderName" text,
    "kind" text NOT NULL,
    "storageId" text NOT NULL,
    "storagePath" text NOT NULL,
    "fileName" text NOT NULL,
    "mimeType" text NOT NULL,
    "sizeBytes" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "issue_attachment_issue_idx" ON "issue_attachment" USING btree ("issueId", "createdAt");
CREATE UNIQUE INDEX "issue_attachment_storage_path_idx" ON "issue_attachment" USING btree ("storageId", "storagePath");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "issue_attachment"
    ADD CONSTRAINT "issue_attachment_fk_0"
    FOREIGN KEY("issueId")
    REFERENCES "campus_issue"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "issue_attachment"
    ADD CONSTRAINT "issue_attachment_fk_1"
    FOREIGN KEY("uploaderId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campusfix
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campusfix', '20261225180821103-m9-media-attachments', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225180821103-m9-media-attachments', "timestamp" = now();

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
