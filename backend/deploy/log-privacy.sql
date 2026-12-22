-- Limit error details for new application sessions only. Keep normal server diagnostics.
BEGIN;
ALTER ROLE denoti IN DATABASE denoti SET log_error_verbosity = 'terse';
ALTER ROLE denoti IN DATABASE denoti SET log_min_error_statement = 'panic';
ALTER ROLE denoti IN DATABASE denoti SET log_parameter_max_length = 0;
ALTER ROLE denoti IN DATABASE denoti SET log_parameter_max_length_on_error = 0;
COMMIT;
