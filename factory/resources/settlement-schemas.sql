-- Settlement SQL Server schemas (bbd_staging)
-- Source: INFORMATION_SCHEMA.COLUMNS
-- Queried: 2026-04-01

-- tbl_ICS (93 columns total, key columns shown)
-- GOTCHA: date columns are CONTDATE and TERMDATE, NOT contracted_on/termination_date
-- ID = the "of_id" / IC_ID
-- SID = secondary ID
CREATE TABLE tbl_ICS (
    ID int NOT NULL,                          -- PK, auto-increment. This is of_id / IC_ID
    CLIENTID int NOT NULL,                    -- FK to tbl_clients.ID
    SID int NOT NULL,
    ROLLUPID int NOT NULL,                    -- FK to tbl_ROLLUPS.ID, 0 if none
    ICSTATUS int NOT NULL,                    -- 1=Active, 2=Inactive
    ICSTATUS_MEMORY int NOT NULL,
    PROFILESTATUS int NOT NULL,
    ICTypeID int NOT NULL,
    IDBusType int NOT NULL,
    CONTDATE datetime NOT NULL,               -- Contracted date
    TERMDATE datetime,                        -- Termination date
    TERMDELAY datetime,
    DOB datetime,                             -- Date of birth
    CREATIONDATE datetime NOT NULL,
    MODIFYDATE datetime NOT NULL,
    FNAME varchar(50),                        -- First name
    MNAME varchar(50),                        -- Middle name
    LNAME varchar(50) NOT NULL,               -- Last name
    ADDR1 varchar(50) NOT NULL,
    ADDR2 varchar(50),
    CITY varchar(50),
    STATE varchar(50),
    BASEDSTATE varchar(50),
    ZIP varchar(50),
    SSN varchar(100),                         -- Encrypted (3DES)
    TAXID varchar(50),
    Email varchar(100),
    phHOME varchar(50),
    phWORK varchar(50),
    phWORKEXT varchar(50),
    phMOBILE varchar(50),
    ACCTNUM varchar(50),                      -- Bank account (encrypted)
    ROUTINGNUM varchar(50),                   -- Bank routing (encrypted)
    DIRECTDEPOSIT int NOT NULL,
    DDTYPE int NOT NULL,
    DDCountry varchar(50),
    ONBlue int NOT NULL,                      -- Payment card flag
    BlueCustID varchar(50),
    BlueCardID varchar(50),
    IssuingState varchar(100),
    License varchar(100),
    ExpirationDate datetime,
    contractor_guid uniqueidentifier,         -- The OLD UAT GUID
    home_client_id bigint,
    tGUID uniqueidentifier NOT NULL,
    partnerContractorId uniqueidentifier NOT NULL
);

-- tbl_clients (100+ columns, key columns shown)
-- FREQUENCY is int, NOT varchar
CREATE TABLE tbl_clients (
    ID int NOT NULL,                          -- PK
    NAME varchar(50) NOT NULL,                -- Client name
    client_guid uniqueidentifier,             -- Used as x-api-key value
    FREQUENCY int NOT NULL,                   -- Payroll frequency enum (int)
    ACTIVE int NOT NULL,
    BASEDSTATE varchar(50) NOT NULL,
    CREATIONDATE datetime NOT NULL,
    TAXID varchar(50),
    EMAIL varchar(50),
    ADDR1 varchar(50) NOT NULL,
    CITY varchar(50) NOT NULL,
    STATE varchar(50) NOT NULL,
    ZIP varchar(50) NOT NULL
);

-- tbl_ROLLUPS
CREATE TABLE tbl_ROLLUPS (
    ID int NOT NULL,                          -- PK
    CLIENTID int NOT NULL,                    -- FK to tbl_clients.ID
    ROLLUP_NAME varchar(100),
    TAXID varchar(50),                        -- Encrypted TIN
    OWNER_SSN varchar(50)                     -- Used for master/sub detection
);

-- ICM tables (icm_uat database)

CREATE TABLE ICM_IndependentContractors (
    Id int NOT NULL,
    ClientLocationId int NOT NULL,            -- FK to ICM_ClientLocations
    externalid int NOT NULL                   -- Maps to tbl_ICS.ID
);

CREATE TABLE ICM_ClientLocations (
    Id int NOT NULL,
    ClientId int NOT NULL                     -- FK to ICM_Clients
);

CREATE TABLE ICM_Clients (
    Id int NOT NULL,
    numericid int NOT NULL                    -- The IcmClientId returned by the API
);
