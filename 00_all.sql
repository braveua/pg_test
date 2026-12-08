\set ON_ERROR_STOP on

\set dbname bh_test
\set dbuser testuser
\set dbpass password


\ir 01_create_database_user.sql 
\ir 02_create_table.sql 
\ir 03_fill_table.sql 