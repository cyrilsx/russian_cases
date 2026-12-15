# AGENTS.md — project instructions for AI coding assistants (Mistral Code, etc.)

## What this project is
`russian_cases` — a bilingual (fr/en) quiz app for Russian grammatical cases:
- `backend/` — Spring Boot 4.1.2 REST API, **Java 25**, H2 (dev) / PostgreSQL (prod via env), JWT auth, roles `USER`/`ADMIN`, serves the webapp jar
- `webapp/` — static fr/en SPA (vanilla JS) packaged as a jar and served by the backend at `/`
- `android/` — Kotlin Android app (built on **JDK 8** with Android SDK)
- `deploy/` — deployment assets: `exoscale/`, `infomaniak/` (k8s manifests, VM script, `terraform/` IaC)
- `CHANGELOG.md` — Keep a Changelog; user-facing changes go under `[Unreleased]`

## Build & test (exact commands)
```bash
# backend + webapp (needs JDK 25, e.g. Temurin)
mvn -B -ntp clean verify -pl webapp,backend          # tests included (24+ tests)

# android (needs JDK 8 + ANDROID_HOME pointing to an SDK with platform 29/36 + build-tools)
JAVA_HOME=<jdk8> ANDROID_HOME=<sdk> mvn -B -ntp clean package -pl android
```
CI (`.github/workflows/ci.yml`) runs both on every push/PR: backend+webapp on JDK 25, webapp contract checks, Android APK on JDK 8, and a Jib image job.

## Conventions
- **i18n**: every user-facing string in fr AND en (backend `messages*.properties`, webapp `i18n` in `app.js`, Android `values/` + `values-fr/`)
- **API**: REST under `/api/...`; admin endpoints under `/api/admin/**` (ADMIN role); errors localized via `messages*.properties`; public health check at `GET /actuator/health`
- **Tests**: add/adjust tests for any behavior change (`backend/src/test/...`, `@SpringBootTest(webEnvironment = RANDOM_PORT)`, `@ActiveProfiles("test")`); keep them green
- **Security**: never commit secrets; prod config comes from env vars (`application-prod.properties`: `APP_JWT_SECRET`, `APP_ADMIN_PASSWORD`, `SPRING_DATASOURCE_*`); strict headers (CSP/HSTS) are already configured
- **Docs**: update `README.md` (API table, deployment) and `CHANGELOG.md` `[Unreleased]` for user-facing changes

## Git / PR workflow (important)
- Work on a branch `vibe/<short-slug>-b332e1` created from `origin/main`
- Commit focused changes; push with `git push -u origin <branch>`
- Open a **draft PR** to `main` with the `gh` CLI:
  `gh pr create --repo cyrilsx/russian_cases --draft --head <branch> --base main --title "..." --body-file <file>`
  (write title/body to files first — never inline `"$(...)"`)
- **Never push to `main` directly** — a repository ruleset requires pull requests (GH013), and CLI merges are blocked; the maintainer merges in the GitHub UI after CI is green
- Report the PR URL and monitor CI: `gh run list --repo cyrilsx/russian_cases --branch <branch> --limit 1`; fix failures and push again
- In this sandbox: `gh` is effectively read-only for mutations (no `pr merge`, no package visibility changes); no Docker daemon; JDK/Maven/SDK must be provisioned under `$HOME/tools` if missing

## Deployment quick reference
- Container image (Jib, published by CI on `main`): `ghcr.io/cyrilsx/russian_cases/backend:latest` (+ commit-SHA tag); make the package public once in the GitHub UI
- Run prod: `SPRING_PROFILES_ACTIVE=prod APP_JWT_SECRET=... APP_ADMIN_PASSWORD=... docker run -p 8080:8080 ghcr.io/cyrilsx/russian_cases/backend:latest`
- Infomaniak: `deploy/infomaniak/terraform/` (infra + app modules, see its README); Exoscale: README *Déploiement* section; LB health check = `GET /actuator/health`
