-- Run in a single transaction. Serialize concurrent first starts.
SELECT pg_advisory_xact_lock(4318201);
SELECT NOT EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public') AS fresh \gset
\if :fresh
  \getenv hash PILOT_HASH
  \ir baseline.sql
  SET LOCAL search_path = public;
  WITH account AS (
    INSERT INTO login (email, password, role_id, role)
    SELECT 'admin@committeeos.example', :'hash', role_id, role_name
    FROM roles WHERE role_name = 'ADMIN'
    RETURNING login_id
  )
  INSERT INTO users (login_id, name, is_onboarded, account_status)
  SELECT login_id, 'Campus Pilot Admin', true, 'ACTIVE' FROM account;

  WITH club AS (
    INSERT INTO committee (committee_name, committee_info)
    VALUES ('Campus Coding Club', 'Peer workshops and practical coding challenges.'),
           ('Cultural Council', 'Student performances, music and campus festivals.'),
           ('Green Campus', 'Volunteer drives and sustainability projects.')
    RETURNING committee_id, committee_name
  )
  INSERT INTO events (committee_id, event_name, venue, event_date, max_participants)
  SELECT committee_id, 'Web Development Workshop', 'Computer Lab 2',
         CURRENT_DATE + interval '10 days 14 hours', 40
  FROM club WHERE committee_name = 'Campus Coding Club';
\endif
