# CommitteeOS release guide

## What runs where

The Angular site sends requests to the Spring Boot API. Only the API connects to PostgreSQL. For example, a student creates an account through POST /api/auth/register. Spring validates the request and stores a password hash and student profile together. In production the student waits for administrator review. Local development allows immediate registration and optional welcome mail after the transaction completes. A mail failure does not undo the account.

On login the API checks the password and account status and returns a signed token. Angular stores it in local storage and attaches it to subsequent requests. The API loads the current role and checks permissions. Signing out clears the browser's copy. Existing issued tokens can remain usable until expiry, so plan revocation before rollout.

| Check | What it confirms |
| --- | --- |
| /health | The API answers HTTP requests |
| /ready | The API can read the student role in PostgreSQL. HTTP 503 means the query failed or the role is missing |
| /status.html | A human-readable view of both checks |
| Registration and login tests | The application can write an account and authenticate it in the test database |

## Reproduce the checks

Use an isolated PostgreSQL 17 database with no real records. Create it once using database/baseline.sql with psql -1 -v ON_ERROR_STOP=1. Configure the variables from the README for that database. Set SPRING_JPA_HIBERNATE_DDL_AUTO=validate and APP_MAIL_ENABLED=false. Run the Maven wrapper with verify. Run npm ci, npm test -- --watch=false --browsers=ChromeHeadless and npm run build in committee-management. The GitHub workflow repeats these checks on push and pull request once published.

## Deployment configuration

1. For a fresh PostgreSQL 17 database, apply the baseline as a migration owner. Give the application a separate runtime role with schema usage, table DML and sequence usage. For an existing database, back up first and test a reviewed incremental migration on a copy. Neither the baseline nor the legacy reset script is an upgrade.
2. Supply SPRING_PROFILES_ACTIVE=prod, DB_URL, DB_USERNAME, DB_PASSWORD, JWT_SECRET and FRONTEND_URL from the host. Set the exact HTTPS frontend origin without a trailing slash. Use a unique random signing key per environment, shared by all API replicas. Replace any formerly committed or reused credentials. The production profile validates the schema and disables interactive API documentation.
3. Run java -jar target/committee-api.jar or build the root Dockerfile. PORT defaults to 8080. Mount durable storage writable by the container user at /app/uploads. Use one API instance until shared storage and concurrent updates have been verified.
4. Serve committee-management/dist/committee-management/browser over HTTPS. Route /api/ and /uploads/ to Spring before the Angular fallback. The Vercel rewrites point to the repository's original Render hostname. Verify ownership and replace it for any other deployment. Keep readiness monitoring on the API host.
5. Monitor HTTP errors, latency, database connections, storage and mail failures. Retain a previous application artifact and database snapshot. Rehearse restoring both database and uploads in staging. Roll back application and schema as a compatible pair.

## Campus operations

- The production profile sets app.review-students=true. Provision an authorized administrator through the institution before opening registration. In Users, filter to pending students, check the name and email against the college roster, confirm the applicant owns the address independently and record the decision. The system does not automatically verify mailbox ownership or notify the student of approval. Rejected records remain in the database.
- Set the server time zone to the campus time zone. Event dates use local wall time. Calendar files are reminders, not registration confirmations. The event planner is a printable draft. Only a signed-in organizer can turn it into a published event.
- Pending applications do not reserve seats. Registrations and approvals close at the scheduled start, on cancellation or completion, or when approved attendance reaches capacity. Review applications before the start. Confirm the local convention for walk-ins before use.
- The bundled Nginx example listens on loopback behind a TLS terminator. Configure trusted client IP forwarding and tune the login and registration limits for campus NAT before use. Otherwise requests may share a single limit. Test proxy configuration in staging. The example does not apply to Vercel.
- Use scripts/Verify-Restore.ps1 with PGHOST, PGPORT, PGUSER and a protected PostgreSQL credential source. Pass -SourceDatabase and -BackupDirectory. It creates a custom archive and an isolated restore on the same server, verifies roles and basic queries and retains both copies. This is a rehearsal. Schedule encrypted off-site backups separately, include uploads, test restoration on another host, and expire retained copies under the institution's policy.

## Before accepting customer data

- Choose the first administrator through an approved provisioning process. Public registration creates students only. Verify independent student, faculty and admin journeys, including approvals, attendance and account recovery.
- Define whether this is a single-campus installation. Do not share one database across independent customer institutions without tested data separation.
- Verify identity ownership, account recovery, session revocation and request limits. Review file content checks, storage permissions and public access to media.
- Run staging load and accessibility checks, verify real SMTP delivery, test backups and agree on incident ownership. Review dependencies, licensing and deployment configuration before release.
- Supply approved privacy, retention, terms and support information appropriate to the institution. The landing page no longer links to placeholder policies.
