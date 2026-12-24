# CampusFix Environment Configuration Guide

This document defines environment separation (`development`, `staging`, `production`, `test`), required runtime variables and secrets, URL resolution rules, CORS/cookie configuration, and secret hygiene.

---

## 1. Environment Matrix

| Environment | Serverpod Config | Database | Public API Scheme/URL | Secret Source | Purpose |
|---|---|---|---|---|---|
| `development` | `config/development.yaml` | Local PostgreSQL (`localhost:8090`, DB `hello_serverpod`) | `http://localhost:8080` | `config/passwords.yaml` (`development:`) | Local feature development |
| `test` | `config/test.yaml` | Ephemeral PostgreSQL (`.serverpod/test/pgdata`, port `8090`, DB `hello_serverpod_test`) | `http://localhost:0` (ephemeral port) | `config/passwords.yaml` (`test:`) | Automated server integration tests |
| `staging` | `config/staging.yaml` (or managed on `scloud`) | Staging Managed PostgreSQL | `https://api-staging.<domain>` | `scloud password set` / `SERVERPOD_PASSWORD_*` | Pre-release QA and migration rehearsal |
| `production` | `config/production.yaml` (or managed on `scloud`) | Production Managed PostgreSQL | `https://api.<domain>` | `scloud password set` / `SERVERPOD_PASSWORD_*` | Live campus deployment |

---

## 2. Backend Secrets & Required Keys

Serverpod reads secrets from `hello_serverpod_server/config/passwords.yaml` locally, or from `SERVERPOD_PASSWORD_<key>` environment variables in containers and Serverpod Cloud. Copy `hello_serverpod_server/config/passwords.yaml.example` to `config/passwords.yaml` for local setups (gitignored).

| Key (`passwords.yaml` / `scloud password set`) | Minimum Requirement (Verified in Serverpod 4.2) | Purpose |
|---|---|---|
| `database` | Strong random password (managed automatically on Serverpod Cloud) | PostgreSQL role password for the active `runmode` |
| `serviceSecret` | Strong random string (staging/production) | Internal Serverpod Insights / service-to-service secret |
| `jwtRefreshTokenHashPepper` | >= 32 random bytes (hex or base64 string) | Server-side pepper for hashing JWT refresh tokens |
| `jwtHmacSha512PrivateKey` | >= 64 random bytes (hex or base64 string) | HMAC-SHA512 signing key for access JWTs |
| `emailSecretHashPepper` | >= 32 random bytes (hex or base64 string) | Pepper for `EmailIdp` verification & reset codes |
| `adminEmails` | Optional comma/semicolon/whitespace-separated email list | Server-side bootstrap allowlist checked in `assignInitialRoleScopes` |
| `emailProvider` / `emailFrom` / `emailApiKey` | Optional (`resend`, `sendgrid`, or `brevo`; or `resendApiKey` / `sendgridApiKey` / `brevoApiKey`) | Optional custom HTTPS email delivery for self-hosted deployments; omitted on Serverpod Cloud so built-in `ServerpodCloudEmailIdpConfig` (`scloudAuthEmailKey`) handles signup/reset emails automatically |

### Generating cryptographically strong secrets locally

**PowerShell (Windows):**
```powershell
function New-HexSecret([int]$bytes) {
  $buf = New-Object byte[] $bytes
  [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($buf)
  ($buf | ForEach-Object { $_.ToString("x2") }) -join ""
}

# Example lengths:
New-HexSecret 32  # jwtRefreshTokenHashPepper, emailSecretHashPepper
New-HexSecret 64  # jwtHmacSha512PrivateKey
```

**POSIX / OpenSSL (macOS / Linux / CI):**
```bash
openssl rand -hex 32  # jwtRefreshTokenHashPepper, emailSecretHashPepper
openssl rand -hex 64  # jwtHmacSha512PrivateKey
```

> **Security Rules:**
> - Always use **distinct** secret values across `development`, `test`, `staging`, and `production`.
> - Never commit `config/passwords.yaml`, `android/key.properties`, `.jks`/`.keystore` files, `.env` files, or cloud tokens.
> - Never pass `-t` / `--token` on shared shell logs or commit secrets to GitHub Actions workflow YAML.

---

## 3. Non-Secret Server Configuration (`staging.yaml` & `production.yaml`)

> Note: `.scloudignore` excludes `config/*.yaml` when deploying via `scloud`, because Serverpod Cloud automatically configures hostnames, ports, TLS termination, and database connectivity. For Docker / self-hosted deployments using `hello_serverpod_server/Dockerfile`, update `config/staging.yaml` and `config/production.yaml` before building:

1. **Public Hostnames & TLS:**
   - Replace `api.examplepod.com`, `insights.examplepod.com`, and `app.examplepod.com` with your real staging/production hostnames (`publicPort: 443`, `publicScheme: https`).
2. **Database Host:**
   - Replace `database.host: localhost` with your managed PostgreSQL hostname (e.g., RDS / Cloud SQL / private VPC address).
3. **Logging:**
   - Keep `sessionLogs.consoleEnabled: false` (or `true` with `consoleLogFormat: json` when shipping structured stdout logs to CloudWatch/Cloud Logging).
   - Never log plaintext passwords, JWTs, refresh tokens, or verification codes in `staging` or `production`.
4. **CORS & HttpOnly Auth Cookies (`allowedOrigins` & `authCookie`):**
   - If Flutter Web is served from a separate origin (e.g., `https://app.<domain>` calling `https://api.<domain>`), uncomment `allowedOrigins:` and `authCookie:` in `config/production.yaml` / `config/staging.yaml`:
     ```yaml
     authCookie:
       sameSite: lax
       secure: true
     allowedOrigins:
       - https://app.yourcampusdomain.com
     ```

---

## 4. Flutter Client URL & Build Configuration

`hello_serverpod_flutter/lib/client.dart` resolves the backend endpoint using `serverpod_flutter`'s `getServerUrl()`:
1. First checks compile-time `--dart-define=SERVER_URL=...`.
2. Otherwise loads `assets/config.json` (in local builds `{"apiUrl": "http://localhost:8080"}`; when served directly by Serverpod's web server, `/assets/assets/config.json` is dynamically served by `AppConfigRoute` in `hello_serverpod_server/lib/server.dart`).
3. Otherwise falls back to `http://$localhost:8080/`.

| Target | Development | Staging / Production |
|---|---|---|
| **Web (hosted on Serverpod)** | Default (`AppConfigRoute` supplies `apiServer` URL) | Automatic via `AppConfigRoute`, or `--dart-define=SERVER_URL=https://api.<domain>/` |
| **Web (separate static CDN)** | N/A | `--dart-define=SERVER_URL=https://api.<domain>/` required |
| **Android** | `--dart-define=SERVER_URL=http://<LAN-IP>:8080/` (or `http://10.0.2.2:8080/` for emulator) | `--dart-define=SERVER_URL=https://api.<domain>/` required |

---

## 5. Android Signing Environment

Copy `hello_serverpod_flutter/android/key.properties.example` to `hello_serverpod_flutter/android/key.properties` (excluded from Git by `.gitignore` and `android/.gitignore`):
- `storePassword`
- `keyPassword`
- `keyAlias`
- `storeFile` (path relative to `hello_serverpod_flutter/android/`, e.g. `../campusfix-upload-keystore.jks`)
