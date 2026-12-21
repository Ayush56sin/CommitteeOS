# Running the CommitteeOS pilot

The [Render Blueprint](../render.yaml) defines one free web service and a private PostgreSQL 17 database in Singapore. The app and API share a hostname. Production review is enabled and automatic deployment is off. Check the [free plan limits](https://render.com/docs/free) before each trial.

## Open the pilot

1. After the service reports healthy, visit its HTTPS address. Check `/ready` for an UP response and verify that the Campus Coding Club is listed.
2. In the web service's Render dashboard, open Environment and privately view `PILOT_ADMIN_PASSWORD`. Sign in as `admin@committeeos.example` and change the password immediately. The initial value is used only when creating an empty database. Changing the environment variable later does not reset the account.
3. Create a faculty account in the administrator workspace and assign a sample committee. Share its credentials privately with the designated tester.
4. Send students only the public site address. Ask them to use fictional data and unique test passwords. Review pending sign-ups in Users. Never share the administrator login.
5. Have a student apply to a committee, register for the sample workshop and check in during an attendance session. Ask the organizer to verify the attendance record.

## Limits and closeout

- The free web service sleeps after 15 idle minutes. Allow time for startup before a live demonstration.
- Uploaded media is temporary and may disappear on restart. Database records survive web restarts but free Render PostgreSQL expires after 30 days. End the pilot or export any necessary test results well before expiry.
- No mail service is configured. Coordinate approvals directly. Keep real student records, photographs and confidential documents out of this trial.
- The [container check](../.github/workflows/pilot.yml) exercises a fresh database and a restart with a disposable login. Before deploying updates, check both this workflow and the main verification workflow.
- For longer use, review the [release checklist](RELEASE.md) including storage, identity verification, rate limits and backups.
