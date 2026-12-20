\getenv app_password DENOTI_DB_PASSWORD
CREATE ROLE denoti LOGIN PASSWORD :'app_password' NOSUPERUSER NOCREATEDB NOCREATEROLE;
REVOKE ALL ON DATABASE denoti FROM PUBLIC;
-- The API creates its schema on startup and never connects as postgres.
GRANT CONNECT, CREATE ON DATABASE denoti TO denoti;
