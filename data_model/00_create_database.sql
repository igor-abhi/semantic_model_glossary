-- ============================================================
-- Auto Finance Analytics - Database & Schema Setup
-- SQL Server 2019+
-- Run this script first before all other scripts
-- ============================================================

USE master;
GO

-- Create database if it does not exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'AutoFinanceDB')
BEGIN
    CREATE DATABASE [AutoFinanceDB]
        COLLATE SQL_Latin1_General_CP1_CI_AS;
END
GO

USE [AutoFinanceDB];
GO

-- ============================================================
-- Schemas
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dbo')
    EXEC sp_executesql N'CREATE SCHEMA [dbo]';
GO

-- Staging schema for ETL landing zone
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg')
    EXEC sp_executesql N'CREATE SCHEMA [stg]';
GO

-- Reporting / mart schema for pre-aggregated views
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'rpt')
    EXEC sp_executesql N'CREATE SCHEMA [rpt]';
GO

PRINT 'Database and schemas created successfully.';
GO
