-- *************************************************************
-- IBM FileNet Content Manager GCD preparation script for Oracle
-- *************************************************************
-- Usage:
-- Use Oracle sql command-line to execute the template file using @{file} option and user as SYSDBA
-- sqlplus / as sysdba
-- @createGCDDB.sql

-- Please ensure you already have existing oracle instance.
-- If your oracle instance does not support multi-tenant architecture, comment out follow lines:
CREATE PLUGGABLE DATABASE ORCL ADMIN USER ORCL_admin IDENTIFIED BY "FN570gcd" ROLES=(DBA);
ALTER PLUGGABLE DATABASE ORCL OPEN READ WRITE;
ALTER PLUGGABLE DATABASE ORCL save state;
ALTER SESSION SET CONTAINER=ORCL;

-- Create tablespace
-- Please make sure you change the DATAFILE and TEMPFILE to your Oracle database.
CREATE TABLESPACE ORCLDATATS DATAFILE '/home/oracle/orcl/ORCLDATATS.dbf' SIZE 200M REUSE AUTOEXTEND ON NEXT 20M EXTENT MANAGEMENT LOCAL SEGMENT SPACE MANAGEMENT AUTO ONLINE PERMANENT;
CREATE TEMPORARY TABLESPACE ORCLDATATSTEMP TEMPFILE '/home/oracle/orcl/ORCLDATATSTEMP.dbf' SIZE 200M REUSE AUTOEXTEND ON NEXT 20M EXTENT MANAGEMENT LOCAL;

-- Create a new user for ORCL
CREATE USER FN570GCD PROFILE DEFAULT IDENTIFIED BY "FN570gcd" DEFAULT TABLESPACE ORCLDATATS TEMPORARY TABLESPACE ORCLDATATSTEMP ACCOUNT UNLOCK;
-- Provide quota on all tablespaces with GCD tables
ALTER USER FN570GCD QUOTA UNLIMITED ON ORCLDATATS;
ALTER USER FN570GCD DEFAULT TABLESPACE ORCLDATATS;
ALTER USER FN570GCD TEMPORARY TABLESPACE ORCLDATATSTEMP;

-- Allow the user to connect to the database
GRANT CONNECT TO FN570GCD;
GRANT ALTER session TO FN570GCD;

-- Grant privileges to create database objects
GRANT CREATE SESSION TO FN570GCD;
GRANT CREATE TABLE TO FN570GCD;
GRANT CREATE VIEW TO FN570GCD;
GRANT CREATE SEQUENCE TO FN570GCD;

-- Grant access rights to resolve XA related issues
GRANT SELECT on pending_trans$ TO FN570GCD;
GRANT SELECT on dba_2pc_pending TO FN570GCD;
GRANT SELECT on dba_pending_transactions TO FN570GCD;
GRANT SELECT on DUAL TO FN570GCD;
GRANT SELECT on product_component_version TO FN570GCD;
GRANT SELECT on USER_INDEXES TO FN570GCD;
GRANT EXECUTE ON DBMS_XA TO FN570GCD;
EXIT;
