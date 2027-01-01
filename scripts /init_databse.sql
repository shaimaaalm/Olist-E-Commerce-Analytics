/*
==================================================
Create Database and Schemas
==================================================
Script Purpose:
    This script creates a new database named 'olistdata' after checking if it already exists.
    If the database exists, it is dropped and recreated. 

WARNING:
    Running this script will drop the entire 'olistdata' database if it exists.
    All data in the database will be permanently deleted. Proceed with caution
    and ensure you have proper backups before running this script.

USE compute_WH;
GO

-- Drop and recreate the 'olistdata' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'olistdata')
BEGIN
    ALTER DATABASE olistdata SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE olistdata;
END;
GO

-- Create the 'olistdata' database
CREATE DATABASE olistdata;
GO

USE DataWarehouse;
GO
