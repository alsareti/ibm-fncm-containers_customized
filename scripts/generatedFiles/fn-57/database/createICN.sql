-- ***************************************************
-- IBM Content Navigator preparation script for Oracle
-- ***************************************************
-- Usage:
-- Use Oracle sql command-line to execute the template file using @{file} option and user as SYSDBA
-- sqlplus / as sysdba
-- @createICNDB.sql

-- Please ensure you already have existing oracle instance.
-- If your oracle instance does not support multi-tenant architecture, comment out follow lines:
CREATE PLUGGABLE DATABASE ORCL ADMIN USER ORCL_admin IDENTIFIED BY "icndb" ROLES=(DBA);
ALTER PLUGGABLE DATABASE ORCL OPEN READ WRITE;
ALTER PLUGGABLE DATABASE ORCL save state;
ALTER SESSION SET CONTAINER=ORCL;

-- Create a new user
-- Note: the Operator default for schema is ICNDB
CREATE USER ICNDB IDENTIFIED BY "icndb";

-- Allow the user to connect to the database
GRANT CONNECT TO ICNDB;

-- Provide quota on all tablespaces with tables
GRANT UNLIMITED TABLESPACE TO ICNDB;

-- Grant privileges to create database objects:
GRANT RESOURCE TO ICNDB;
GRANT CREATE VIEW TO ICNDB;

-- Grant access rights to resolve lock issues
GRANT EXECUTE ON DBMS_LOCK TO ICNDB;

-- Grant access rights to resolve XA related issues:
GRANT SELECT ON PENDING_TRANS$ TO ICNDB;
GRANT SELECT ON DBA_2PC_PENDING TO ICNDB;
GRANT SELECT ON DBA_PENDING_TRANSACTIONS TO ICNDB;
GRANT EXECUTE ON DBMS_XA TO ICNDB;

-- Create tablespaces
-- Please make sure you change the DATAFILE and TEMPFILE to your Oracle database.
-- Note: the Operator default for the tablesapce is ICNDB
CREATE TABLESPACE ICNDB_TS
    DATAFILE '/home/oracle/orcl/ORCLTS.dbf' SIZE 200M REUSE
    AUTOEXTEND ON NEXT 20M
    EXTENT MANAGEMENT LOCAL
    SEGMENT SPACE MANAGEMENT AUTO
    ONLINE
    PERMANENT
;

CREATE TEMPORARY TABLESPACE ORCLTSTEMP
    TEMPFILE '/home/oracle/orcl/ORCLTSTEMP.dbf' SIZE 200M REUSE
    AUTOEXTEND ON NEXT 20M
    EXTENT MANAGEMENT LOCAL
;


-- Alter existing schema
ALTER USER ICNDB
    DEFAULT TABLESPACE ICNDB_TS
    TEMPORARY TABLESPACE ORCLTSTEMP;

GRANT CONNECT, RESOURCE to ICNDB;
GRANT UNLIMITED TABLESPACE TO ICNDB;
GRANT CREATE TRIGGER TO ICNDB;
EXIT;
