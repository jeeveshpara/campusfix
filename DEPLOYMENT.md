# CampusFix Deployment Guide

This guide covers the production architecture, hosting options, pre-deployment blockers, release preparation for Serverpod 4.2, Flutter Web, Android, and PostgreSQL, and step-by-step rollout verification.

> **Pre-Deployment Checklist (Infrastructure & Release Steps Remaining)**
> Application code is production-ready for Serverpod Cloud (`LoginScreen`, `RegisterScreen`, and `ForgotPasswordScreen` are wired to `endpoints.emailIdp`, `CampusFixAuthStorage` persists sessions via `FlutterSecureStorage` across WebCrypto/Android Keystore, and `campus_fix_auth.dart` uses `ServerpodCloudEmailIdpConfig` on Serverpod Cloud plus optional Resend/SendGrid/Brevo HTTPS email delivery for self-hosted deployments).
> Before running live rollout commands, finish these environment items:
> 1. **`scloud.yaml` ownership mismatch:** `hello_serverpod_server/scloud.yaml` currently lists `projectId: "harshabcd9"`, which does not belong to the authenticated `scloud` account (`jeeveshpara@gmail.com`). Create and link your own globally unique project ID before running `scloud deploy`.
> 2. **Android upload keystore missing:** Play Console / production APK/AAB builds require a locally generated upload keystore and `hello_serverpod_flutter/android/key.properties` (never committed).
> 3. **Optional custom email provider (only for non-Serverpod Cloud hosts):** On Serverpod Cloud, `ServerpodCloudEmailIdpConfig` uses platform-managed `scloudAuthEmailKey` automatically; self-hosted Docker deployments should configure `emailProvider`, `emailFrom`, and `emailApiKey` (or `resendApiKey` / `sendgridApiKey` / `brevoApiKey`).

---

## 1. Production Architecture

CampusFix consists of three coordinated runtime tiers:

1. **Flutter Client Tier (Web + Android):**
   - **Flutter Web:** Static SPA bundle served with HTTPS. Can be served either directly by Serverpod's web server (`hello_serverpod_server/web/app` via `FlutterRoute` in `lib/server.dart`) or on a dedicated static CDN/host (Cloudflare Pages / Firebase Hosting) with SPA rewrites (`/* -> /index.html`).
   - **Android App:** Material 3 release APK / AAB (`com.campusfix.hello_serverpod`) built with `--dart-define=SERVER_URL=https://api.<your-domain>/`.
2. **Serverpod 4.2 Backend Tier (`hello_serverpod_server`):**
   - **API Server (`port: 8080`):** Serves CampusFix RPC endpoints (`CampusIssueEndpoint`) and `serverpod_auth_idp` (`EmailIdp`, JWT refresh).
   - **Insights / Ops Server (`port: 8081`):** Serverpod runtime diagnostics and health inspection.
   - **Web Server (`port: 8082`):** Serves `/assets/assets/config.json` (`AppConfigRoute`), static assets, and optionally the built Flutter Web SPA.
3. **PostgreSQL Database Tier:**
   - Managed PostgreSQL (PostgreSQL 16+ locally; PostgreSQL 17 on Serverpod Cloud) storing `campus_issue`, `complaint_status_history`, and Serverpod auth tables over TLS with connection pooling and scheduled backups.

---

## 2. Hosting Evaluation & Cost Comparison

### Option A: Serverpod Cloud (Recommended)
Native hosting built for Serverpod 4.2 with automated migration application on deploy, built-in TLS, managed PostgreSQL, log streaming (`scloud log`), status checks (`scloud status`), and secret management (`scloud password set`).

| Tier | Official Pricing | Key Capabilities | Limitations |
|---|---|---|---|
| **Starter** | **\$5/month capped** (1-month free trial on first project; no card required for trial) | 1 small podlet, 1 small managed PostgreSQL (PG 17, TLS + pooling), Serverpod subdomains, 2 storage buckets | Future calls disabled; **no automated DB backups**; no custom domains |
| **Growth** (Recommended for Production) | **\$20/month + usage** | 1 custom domain (`scloud domain attach`), 10 storage buckets, future calls enabled, dynamic scaling, **automated DB backups** (`scloud db schedule`) | Higher monthly base cost than Starter |
| **Enterprise** | **\$799/month + usage** | Up to 10 custom domains, unlimited storage buckets, prioritized support | Overkill for initial campus rollout |

### Option B: Self-Hosted Container Alternatives
The repository includes `hello_serverpod_server/Dockerfile` (multi-stage Dart `3.12.2` build + Alpine runtime exposing ports `8080`, `8081`, `8082`) for alternative hosting:
- **Cloud Run / Fly.io / Railway + Managed PostgreSQL + Cloudflare Pages:**
  - *Pros:* Flexible custom networking, VPC peering, pay-per-use scaling or separate web CDN.
  - *Cons:* You must configure HTTPS reverse proxy/load balancer routing across ports `8080`/`8081`/`8082`, supply `config/production.yaml` overrides with real hostnames and DB host, run `bin/main.dart --apply-migrations` safely on deploy, and manage PostgreSQL backups and `allowedOrigins` / `authCookie` headers manually.

---

## 3. Required Accounts & Credentials Checklist

Before deploying, prepare:
1. **Serverpod Cloud account** (`scloud auth login` — currently `jeeveshpara@gmail.com`).
2. **Billing method** (not required for Starter 1-month trial; required for paid Growth plan with automated backups & custom domain).
3. **Custom domain + DNS access** (optional on Starter; required on Growth for `api.<domain>`, `app.<domain>`, `insights.<domain>`).
4. **Custom transactional email credentials (optional):** Only needed if self-hosting outside Serverpod Cloud (`ServerpodCloudEmailIdpConfig` handles verification & reset emails automatically on Serverpod Cloud).
5. **Android Upload Keystore** (`campusfix-upload-keystore.jks` + `hello_serverpod_flutter/android/key.properties`) and **Google Play Console** account (if distributing via Play Store).

---

## 4. Serverpod Cloud Deployment Procedure (Run Only After Approval)

> `.scloudignore` excludes `config/*.yaml` and `config/passwords.yaml` automatically because Serverpod Cloud supplies runtime configuration and injects secrets set via `scloud password set`.

### Step 1: Create and link your own project
From `hello_serverpod_server`:
```powershell
# Verify logged-in account
scloud me

# Choose a globally unique project ID (Starter for trial/staging, Growth for production backups/domain)
scloud project create <your-unique-project-id> --plan=growth --enable-db
```
Update `hello_serverpod_server/scloud.yaml` (`projectId`) or run `scloud project link <your-unique-project-id>`. Never deploy to `"harshabcd9"`.

### Step 2: Set production secrets (never commit to Git)
Generate cryptographically random secrets locally (see `ENVIRONMENT.md`) and register them:
```powershell
scloud password set jwtRefreshTokenHashPepper "<32+-byte-random-secret>"
scloud password set jwtHmacSha512PrivateKey "<64+-byte-random-secret>"
scloud password set emailSecretHashPepper "<32+-byte-random-secret>"
scloud password set adminEmails "admin1@yourcampus.edu,admin2@yourcampus.edu"
```
(Serverpod Cloud manages the `database` password automatically when `--enable-db` is used.)

### Step 3: Build Flutter Web & preview upload tree (`--wet-run`)
Serverpod Cloud uses `pubspec.yaml`'s `serverpod.scripts.flutter_build` or `web/app` if packaged. Verify what `scloud deploy` will upload without touching the cloud:
```powershell
cd hello_serverpod_server
scloud deploy --wet-run --show-files
```

### Step 4: Deploy & inspect status/logs
```powershell
scloud deploy
scloud status
scloud log
```

### Step 5: Optional custom domain setup (Growth plan)
```powershell
scloud domain attach api.yourcampusdomain.com api --project <your-unique-project-id>
scloud domain attach app.yourcampusdomain.com web --project <your-unique-project-id>
scloud domain attach insights.yourcampusdomain.com insights --project <your-unique-project-id>
scloud domain verify api.yourcampusdomain.com --project <your-unique-project-id>
```

---

## 5. Flutter Web Standalone Hosting (Alternative to Serverpod Web Server)

If hosting Flutter Web on a separate static host (Cloudflare Pages, Firebase Hosting, Netlify, Nginx):
1. Build with the explicit HTTPS API URL (so `getServerUrl()` does not fall back to `assets/config.json`'s `http://localhost:8080`):
   ```powershell
   cd hello_serverpod_flutter
   flutter build web --release --no-pub --base-href / --dart-define=SERVER_URL=https://api.yourcampusdomain.com/
   ```
2. **SPA Routing:** Configure your static host to rewrite unknown paths to `/index.html` with HTTP `200` (e.g., `_redirects`: `/* /index.html 200` for Cloudflare Pages/Netlify, or `rewrites` in `firebase.json`).
3. **CORS & Cookies:** Because the static host origin differs from the API origin, configure `allowedOrigins` (and `authCookie` if using cookie auth) in `config/production.yaml` (or Serverpod Cloud web variables) to allow `https://app.yourcampusdomain.com`.
4. **Offline Font Safety:** `hello_serverpod_flutter/assets/google_fonts/` is bundled in `pubspec.yaml`, ensuring Inter typography renders cleanly without internet font fetches.

---

## 6. Android Production Release Preparation

Current configuration in `hello_serverpod_flutter/android/app/build.gradle.kts` and `AndroidManifest.xml`:
- **App Name:** `CampusFix`
- **Application ID:** `com.campusfix.hello_serverpod` (confirm final reverse-domain ID before first Google Play upload)
- **Version:** Driven by `hello_serverpod_flutter/pubspec.yaml` (`version: 1.0.0+1` -> `versionName` / `versionCode`)
- **Signing:** `build.gradle.kts` reads `hello_serverpod_flutter/android/key.properties` when present, and fails fast if `-PrequireReleaseSigning=true` is passed without `key.properties`.

### Generating a local upload keystore (do once, store offline safely)
```powershell
keytool -genkey -v -keystore hello_serverpod_flutter\campusfix-upload-keystore.jks `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Copy `hello_serverpod_flutter/android/key.properties.example` to `hello_serverpod_flutter/android/key.properties` and fill in the real keystore password, key password, alias, and relative `storeFile`. Verify `git status` shows neither `key.properties` nor `*.jks` is tracked.

### Building signed production Android artifacts
```powershell
cd hello_serverpod_flutter
flutter build appbundle --release --no-pub `
  --dart-define=SERVER_URL=https://api.yourcampusdomain.com/ `
  --android-project-arg=requireReleaseSigning=true

# Or signed release APK for direct sideloading/QA:
flutter build apk --release --no-pub `
  --dart-define=SERVER_URL=https://api.yourcampusdomain.com/ `
  --android-project-arg=requireReleaseSigning=true
```
*(Pass `-PrequireReleaseSigning=true` via Gradle or `--android-project-arg` if your Flutter toolchain forwards Gradle properties, or run `.\android\gradlew.bat assembleRelease -PrequireReleaseSigning=true` from `hello_serverpod_flutter\android` after a Flutter build.)*

---

## 7. CI/CD Verification Workflow

`.github/workflows/ci.yml` runs on pushes to `main` and all pull requests (**verification only — no automatic deployments**):
- `dart format --output=none --set-exit-if-changed` on server and Flutter `lib` + `test` directories
- `dart analyze hello_serverpod_server hello_serverpod_flutter` and `flutter analyze --no-pub`
- `dart test test/campus_issue_validation_test.dart`
- `dart test test/integration/campus_fix_integration_test.dart` using ephemeral CI-generated `test` secrets and `ephemeralDatabase: true`
- `flutter test --no-pub`
- `flutter build web --release --no-pub --base-href / --dart-define=SERVER_URL=https://api.campusfix.example/`
- `flutter build apk --debug --no-pub`

---

## 8. Post-Deploy Verification & Troubleshooting

1. **API & TLS check:** Verify HTTPS certificate and reachability on `https://api.<domain>/` and `/assets/assets/config.json`.
2. **Database migration check:** Confirm `serverpod_migrations` matches `hello_serverpod_server/migrations/migration_registry.txt` (`20261221202159079-campusfix-auth-fk-and-audit`).
3. **Logs & health:** Inspect `scloud status` and `scloud log` for startup errors, missing `SERVERPOD_PASSWORD_*` keys, or auth initialization warnings.
4. **Common issues:**
   - *Flutter Web hits `localhost:8080`*: Built without `--dart-define=SERVER_URL=...` when hosted outside Serverpod's own web server.
   - *Browser CORS rejection*: Separate web origin missing from `allowedOrigins`.
   - *Android fails to connect to HTTPS API*: Verify valid CA-signed TLS certificate on `api.<domain>` and `INTERNET` permission in `AndroidManifest.xml` (already present).
   - *Users do not receive signup/reset codes*: Confirm transactional email provider integration is implemented in `campus_fix_auth.dart`.
