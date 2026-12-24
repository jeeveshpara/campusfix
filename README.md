# CampusFix

CampusFix is a Flutter (Web + Android) and Serverpod 4.2 + PostgreSQL campus issue reporting and resolution platform.

- **Students** can view a personalized issue dashboard, submit categorized campus complaints (Wi-Fi, Electricity, Classroom, Water, Cleanliness, Other) with building/room details, search/filter their submissions, and track real backend status history.
- **Administrators** can inspect live KPIs, category/status/trend analytics, paginate/filter/search all complaints, assign or reassign complaints to verified admins, update statuses with validated transitions and mandatory resolution remarks, reopen resolved issues when permitted, and soft-delete/archive records while preserving audit history.

---

## Project Layout

- `hello_serverpod_flutter/` — Responsive Material 3 Flutter app (Web + Android)
- `hello_serverpod_server/` — Serverpod 4.2 backend (`CampusIssueEndpoint`, `serverpod_auth_idp` JWT/Email auth, PostgreSQL migrations)
- `hello_serverpod_client/` — Generated Serverpod Dart client (do not edit manually)
- `.github/workflows/ci.yml` — Automated format, analyze, backend tests, Flutter tests, and Web/Android build verification (no auto-deploy)
- [CampusFix Complete Project Documentation](CampusFix_Complete_Project_Documentation.md) — Full SRS, architecture, and implementation status
- [Deployment Guide](DEPLOYMENT.md) — Serverpod Cloud vs alternatives, Web/Android release setup, pre-deploy blockers
- [Environment Guide](ENVIRONMENT.md) — Environment separation (`development`, `test`, `staging`, `production`) and secrets setup
- [Database Backup & Recovery Guide](DATABASE_BACKUP.md) — Migration safety, scheduled backups, `pg_dump`, and restore procedures

---

## Quick Local Setup

### 1. Prerequisites
- Flutter `3.50.3` / Dart `3.14.3` (workspace constraints: Dart `^3.12.2`, Flutter `^3.44.4`)
- PostgreSQL (16+ local or Docker/Serverpod embedded runner)
- Optional for Cloud Ops: Serverpod CLI (`4.2.0`) & Serverpod Cloud CLI (`scloud`)

### 2. Install Workspace Dependencies
```powershell
flutter pub get
```

### 3. Configure Local Secrets (Never Commit)
Copy the template and fill in strong local values:
```powershell
Copy-Item hello_serverpod_server\config\passwords.yaml.example hello_serverpod_server\config\passwords.yaml
```
See [ENVIRONMENT.md](ENVIRONMENT.md) for required key formats (`jwtRefreshTokenHashPepper`, `jwtHmacSha512PrivateKey`, `emailSecretHashPepper`, `adminEmails`).

### 4. Start Backend & Run Flutter
Follow [AGENTS.md](AGENTS.md) to run `hello_serverpod_server` (`serverpod runner start` or `dart bin/main.dart --apply-migrations` against your dev database) and launch `hello_serverpod_flutter`:
```powershell
cd hello_serverpod_flutter
flutter run -d chrome
```

If running `flutter test` behind a local Windows proxy, set `NO_PROXY`:
```powershell
$env:NO_PROXY = "127.0.0.1,localhost"
$env:no_proxy = "127.0.0.1,localhost"
flutter test
```

---

## Verification Commands

```powershell
# Format & static analysis
dart format --output=none --set-exit-if-changed hello_serverpod_server/lib hello_serverpod_server/test hello_serverpod_flutter/lib hello_serverpod_flutter/test
dart analyze hello_serverpod_server hello_serverpod_flutter

# Server unit & isolated ephemeral integration tests
cd hello_serverpod_server
dart test test/campus_issue_validation_test.dart
dart test test/integration/campus_fix_integration_test.dart

# Flutter tests & release builds
cd ..\hello_serverpod_flutter
flutter test
flutter build web --release --no-pub --base-href / --dart-define=SERVER_URL=https://api.yourcampusdomain.com/
```

---

## Pre-Production Readiness Notes

Deployment to live users currently requires completing the remaining blockers tracked in [DEPLOYMENT.md](DEPLOYMENT.md):
1. Wire Milestone 6 (`LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`) to `endpoints.emailIdp` and replace `_InMemoryAuthSuccessStorage` in `hello_serverpod_flutter/lib/client.dart` with persistent Web/Android session storage.
2. Configure a real transactional email provider in `hello_serverpod_server/lib/src/auth/campus_fix_auth.dart` for `staging`/`production`.
3. Update `hello_serverpod_server/scloud.yaml` with your own Serverpod Cloud project ID after approval (do not use `"harshabcd9"`).
4. Provision a local Android upload keystore + `hello_serverpod_flutter/android/key.properties` for Play Store builds.
