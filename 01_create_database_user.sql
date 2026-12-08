DROP DATABASE IF EXISTS :"dbname" WITH (FORCE);      -- Без (FORCE) упадёт при активных подключениях
DROP ROLE IF EXISTS :"dbuser";

CREATE ROLE :"dbuser" WITH LOGIN PASSWORD :'dbpass'; 

CREATE DATABASE :"dbname" OWNER :"dbuser";
