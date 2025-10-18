// HORDE database creation script for postgreSQL
// Original Author: barce@lines.edu
// Date:   Aug-29-1998
// Notes: replace "nobody" with yours httpd username
// Run using:  psql template1 < pgsql_create.sql

CREATE DATABASE horde;

\connect horde

CREATE TABLE horde_pref (
username	text,
lang            varchar(30)
);

GRANT SELECT, INSERT, UPDATE ON horde_pref TO nobody;
