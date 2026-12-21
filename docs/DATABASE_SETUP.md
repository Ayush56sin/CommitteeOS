# PostgreSQL setup

Use PostgreSQL 17. The commands assume a local development server and an existing `postgres` role. For a remote server, specify the intended host and port explicitly. Use a dedicated application role in production.

## Fresh installation

```sh
createdb -U postgres committees_db
psql -X -U postgres -d committees_db -1 -v ON_ERROR_STOP=1 -f database/baseline.sql
psql -X -U postgres -d committees_db -c "SELECT role_name FROM roles ORDER BY role_name"
```

Expect ADMIN, FACULTY and STUDENT. The [baseline](../database/baseline.sql) is for an empty database. The transaction rolls back if a statement fails. Follow the [API setup](../README.md#2-start-the-api) with schema validation enabled. Check [readiness](http://localhost:8080/ready) after startup.

## Integration tests

Create a disposable database once. In a separate PowerShell session, set the API variables from the root README, then override the database URL before running tests.

```powershell
createdb -U postgres committees_test
psql -X -U postgres -d committees_test -1 -v ON_ERROR_STOP=1 -f database/baseline.sql
$env:DB_URL = 'jdbc:postgresql://localhost:5432/committees_test'
$env:SPRING_JPA_HIBERNATE_DDL_AUTO = 'validate'
.\mvnw.cmd verify
```

Tests may write account and event records. Keep the test database separate from campus data. The [CI workflow](../.github/workflows/verify.yml) creates a fresh PostgreSQL service for each run.

## Existing installations

**The legacy `database/database_schema.sql` drops tables.** Never run it on an existing installation. The [migration scripts](../database/migrations/) cover different starting schemas. Review each change against a restored copy before applying it.

1. Back up PostgreSQL and uploaded media together. Verify the backup can be restored.
2. Compare the restored schema with the current baseline. Apply only the changes required for that starting version.
3. Start the API with `SPRING_JPA_HIBERNATE_DDL_AUTO=validate`. Check readiness, login, event registration and attendance before scheduling a rollout.

See the [release guide](RELEASE.md) for restore and rollback procedures.
