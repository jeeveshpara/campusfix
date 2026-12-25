BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_device_token" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "fcmToken" text NOT NULL,
    "platform" text NOT NULL,
    "deviceLabel" text,
    "isActive" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "user_device_token_fcm_idx" ON "user_device_token" USING btree ("fcmToken");
CREATE INDEX "user_device_token_user_idx" ON "user_device_token" USING btree ("authUserId", "isActive");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_notification_preference" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "emailEnabled" boolean NOT NULL,
    "pushEnabled" boolean NOT NULL,
    "realtimeEnabled" boolean NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "user_notif_pref_auth_idx" ON "user_notification_preference" USING btree ("authUserId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "user_device_token"
    ADD CONSTRAINT "user_device_token_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "user_notification_preference"
    ADD CONSTRAINT "user_notification_preference_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campusfix
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campusfix', '20261225183945368-m10-realtime-notifications', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225183945368-m10-realtime-notifications', "timestamp" = now();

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
