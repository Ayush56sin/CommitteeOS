<img align="right" src="committee-management/public/star.png" width="112" alt="CommitteeOS star mascot">

# CommitteeOS

A college committee portal that connects student sign-ups, faculty event planning and campus administration. Follow an event from its announcement through registration and QR attendance, with a separate workspace for each role.

[Web client](committee-management/README.md) · [Database setup](docs/DATABASE_SETUP.md) · [Release guide](docs/RELEASE.md) · [Verification workflow](.github/workflows/verify.yml)

## What each role can do

| Workspace | Typical tasks |
| --- | --- |
| Student | Discover committees, request membership, register for events, check in and manage a profile. |
| Faculty | Coordinate committee activities, share announcements, review registrations and run attendance sessions. |
| Administrator | Manage users and committees, review pending student accounts and oversee campus activity. |

## How it works

```mermaid
flowchart LR
    Web[Angular 19] -->|HTTP /api| API[Spring Boot 3.5]
    API -->|JPA| DB[(PostgreSQL 17)]
    API --> Files[Uploaded media]
    API -. optional .-> Mail[SMTP]
```

The browser sends sign-in details to Spring Boot. The API checks the password hash and account status, then issues a signed token. Angular sends the token on authenticated requests. The server checks permissions before reading or changing campus records.

## Run locally

Install **JDK 25**, **PostgreSQL 17** with its command-line tools, and **Node.js 22.12 or later in the 22.x series** with npm. The Maven wrapper is included. Run these PowerShell commands from the repository root.

### 1. Initialize an empty database

```powershell
createdb -U postgres committees_db
psql -X -U postgres -d committees_db -1 -v ON_ERROR_STOP=1 -f database/baseline.sql
```

For an existing installation, follow the [database guide](docs/DATABASE_SETUP.md) before changing any tables.

### 2. Start the API

```powershell
$env:DB_URL = 'jdbc:postgresql://localhost:5432/committees_db'
$env:DB_USERNAME = 'postgres'
$env:DB_PASSWORD = (Get-Credential -UserName $env:DB_USERNAME -Message 'Local PostgreSQL password').GetNetworkCredential().Password
$key = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($key)
$env:JWT_SECRET = [Convert]::ToBase64String($key)
$env:FRONTEND_URL = 'http://localhost:4300'
$env:SPRING_JPA_HIBERNATE_DDL_AUTO = 'validate'
.\mvnw.cmd spring-boot:run
```

On Linux or macOS export the same variables, generate a fresh secret with `openssl rand -hex 32` and run `./mvnw spring-boot:run`. A new signing key invalidates existing tokens. Store persistent keys in your deployment's secret manager.

Open the [status page](http://localhost:8080/status.html). Both the API and database checks should pass. [Swagger UI](http://localhost:8080/swagger-ui/index.html) is available in development.

### 3. Launch the web client in another terminal

```sh
cd committee-management
npm ci
npm start -- --port 4300
```

Visit [localhost:4300](http://localhost:4300), register a student and sign in. New passwords require at least eight characters. A fresh database has roles but no demo accounts. An authorized campus operator must provision the first administrator. Production registration requires administrator review.

## Tests and deployment

For a temporary college trial, follow the [pilot guide](docs/PILOT.md). It covers the administrator login, test workflow and free hosting limits.

- **API** — Set up a [separate test database](docs/DATABASE_SETUP.md#integration-tests), then run `.\mvnw.cmd verify`.
- **Web** — Run [headless tests and a production build](committee-management/README.md#verification).
- **Release** — Read the [deployment and rollback checklist](docs/RELEASE.md). Configure production secrets, origins, media storage and backups before onboarding students.

`Start-Local.ps1` restarts a preconfigured Windows workstation with a separate PostgreSQL instance on port 55432. For a fresh clone, use the steps above.

## Project background

CommitteeOS builds on [Ayush56sin/Committees-Management-System](https://github.com/Ayush56sin/Committees-Management-System). This repository starts from a new snapshot. Local databases, uploaded files and workstation credentials are excluded.
