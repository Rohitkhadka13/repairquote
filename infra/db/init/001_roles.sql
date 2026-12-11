-- Development-only database roles and test database.
--
-- This file runs once on a fresh Docker volume as the POSTGRES_USER
-- (repairquote_owner). Production credentials are injected separately and must
-- never reuse these values.

CREATE ROLE repairquote_migrator LOGIN PASSWORD 'repairquote_dev_migrator';
CREATE ROLE repairquote_app LOGIN PASSWORD 'repairquote_dev_app';

GRANT CONNECT, CREATE ON DATABASE repairquote TO repairquote_migrator;
GRANT CONNECT ON DATABASE repairquote TO repairquote_app;

CREATE DATABASE repairquote_test OWNER repairquote_owner;
GRANT CONNECT, CREATE ON DATABASE repairquote_test TO repairquote_migrator;
GRANT CONNECT ON DATABASE repairquote_test TO repairquote_app;

\connect repairquote

REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE, CREATE ON SCHEMA public TO repairquote_migrator;
GRANT USAGE ON SCHEMA public TO repairquote_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO repairquote_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO repairquote_app;
ALTER DEFAULT PRIVILEGES FOR ROLE repairquote_migrator IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO repairquote_app;
ALTER DEFAULT PRIVILEGES FOR ROLE repairquote_migrator IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO repairquote_app;

\connect repairquote_test

REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE, CREATE ON SCHEMA public TO repairquote_migrator;
GRANT USAGE ON SCHEMA public TO repairquote_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO repairquote_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO repairquote_app;
ALTER DEFAULT PRIVILEGES FOR ROLE repairquote_migrator IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO repairquote_app;
ALTER DEFAULT PRIVILEGES FOR ROLE repairquote_migrator IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO repairquote_app;
