-- =============================================================================
-- Aras Innovator - Database Initialization
-- Creates the InnovatorSolution database if it does not exist.
-- This script runs automatically when the SQL Server container first starts.
-- =============================================================================

USE master;
GO

-- Create Aras Innovator database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'InnovatorSolution')
BEGIN
    CREATE DATABASE [InnovatorSolution]
        ON PRIMARY (
            NAME = N'InnovatorSolution',
            FILENAME = N'/var/opt/mssql/data/InnovatorSolution.mdf',
            SIZE = 512MB,
            MAXSIZE = UNLIMITED,
            FILEGROWTH = 256MB
        )
        LOG ON (
            NAME = N'InnovatorSolution_log',
            FILENAME = N'/var/opt/mssql/data/InnovatorSolution_log.ldf',
            SIZE = 128MB,
            MAXSIZE = 2048GB,
            FILEGROWTH = 64MB
        )
        COLLATE SQL_Latin1_General_CP1_CI_AS;

    PRINT 'Database InnovatorSolution created successfully.';
END
ELSE
BEGIN
    PRINT 'Database InnovatorSolution already exists. Skipping creation.';
END
GO

-- Set recovery model
ALTER DATABASE [InnovatorSolution] SET RECOVERY SIMPLE;
GO

-- Create Aras login (used by the application)
IF NOT EXISTS (SELECT name FROM sys.server_principals WHERE name = 'innovator')
BEGIN
    CREATE LOGIN [innovator]
        WITH PASSWORD = N'innovator',
        CHECK_EXPIRATION = OFF,
        CHECK_POLICY = OFF;
    PRINT 'Login [innovator] created.';
END
GO

-- Create database user for the login
USE [InnovatorSolution];
GO

IF NOT EXISTS (SELECT name FROM sys.database_principals WHERE name = 'innovator')
BEGIN
    CREATE USER [innovator] FOR LOGIN [innovator];
    ALTER ROLE [db_owner] ADD MEMBER [innovator];
    PRINT 'User [innovator] added to InnovatorSolution.';
END
GO

PRINT 'Database initialization complete.';
GO
