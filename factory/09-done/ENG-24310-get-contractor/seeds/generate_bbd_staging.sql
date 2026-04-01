use bbd_staging
go

create table ACTIVE
(
    TCACCOUNT varchar(100) not null,
    FNAME     varchar(100) not null,
    LNAME     varchar(100) not null
)
go

create table AG
(
    ID varchar(50)
)
go

create table A_XPODetailedSettleData_20181101
(
    ICID                   int          not null,
    CMSID                  int          not null,
    CLIENTID               int          not null,
    CLIENTNAME             varchar(50)  not null,
    MARKETNUMBER           varchar(100) not null,
    MARKETNAME             varchar(100) not null,
    CHECKDATE              datetime     not null,
    CONTRACTNUMBER         varchar(50),
    COMPANYNAME            varchar(50),
    FIRSTNAME              varchar(50),
    LASTNAME               varchar(50)  not null,
    TRANSACTIONID          int          not null,
    TRANSACTIONDESCRIPTION varchar(100) not null,
    AMOUNT                 money        not null,
    MASTERDEDUCTIONID      int          not null,
    INVOICEID              int          not null,
    CATEGORYCLASS          varchar(101),
    VENDORCLASS            int,
    AMOUNTCLASS            varchar      not null,
    ICSTATUS               varchar(50)  not null,
    TERMDATE               datetime,
    TERMDELAY              datetime,
    WEEKENDINGDATE         datetime,
    ITEMGROUP              varchar(101),
    VENDORID               int,
    FINANCIALCLASS         varchar(107),
    CATEGORYID             int,
    DISTRIBUTIONCLASS      varchar(6)   not null
)
go

create table CDC_LSN_Track
(
    TabName       varchar(255),
    FromLSN       binary(10),
    ToLSN         binary(10),
    Lastprocessed datetime
)
go

grant select on CDC_LSN_Track to dwh_acc_prod
go

create table ChargeTypes
(
    Id           int identity
        constraint PK_ChargeTypes
            primary key,
    Name         varchar(255)                                    not null,
    IsActive     bit
        constraint DF_ChargeTypes_IsActive default 1             not null,
    CreationDate datetime
        constraint DF_ChargeTypes_CreationDate default getdate() not null
)
go

create table CmsSoreoReContract
(
    IcId         int,
    NotifiedDate datetime
)
go

create table ConfigDBSynonyms
(
    SynonymName      nvarchar(100) not null
        constraint PK_ConfigDBSynonyms
            primary key,
    ExternalDBName   nvarchar(100) not null,
    SchemaObjectName nvarchar(100) not null
)
go

create table DD
(
    F1           float,
    [Tomko Marc] nvarchar(255),
    Credit       nvarchar(255),
    Checking     nvarchar(255),
    F5           float,
    F6           float,
    F7           float
)
go

create table DropOff_Data
(
    Id                  int identity
        constraint PK_DropOff_Data
            primary key
                with (fillfactor = 90),
    CreationDate        datetime
        constraint DF_DropOff_Data_CreationDate default getdate() not null,
    OFID                int                                       not null,
    BBPA_EffectiveDate  date,
    BBPA_Expiration     date,
    HIPPA_EffectiveDate date,
    HIPPA_Expiration    date,
    BBP_DocId           int,
    BBP_Results         varchar(500),
    Hippa_DocId         int,
    Hippa_Results       varchar(500)
)
go

create table [ENG-7564]
(
    SSN varchar(100) not null
)
go

create table ENG5892
(
    SSN varchar(100) not null
)
go

create table ENG7046
(
    CHECKID int
)
go

create table ENG7488
(
    SSN varchar(255)
)
go

create table ENG8001
(
    FirstName varchar(255),
    LastName  varchar(255)
)
go

create table ENG8935
(
    CHECKID int
)
go

create table FUN
(
    ID int not null
)
go

create table Flex
(
    Id                   int identity
        constraint PK_Flex
            primary key
                with (fillfactor = 90),
    StmClientId          int                              not null,
    IcmClientId          int
        constraint DF_Flex_IcmClientId default 0          not null,
    IcmClientGuid        uniqueidentifier,
    CreationDate         datetime
        constraint DF_Flex_CreationDate default getdate() not null,
    ProcessDate          datetime,
    Dob                  date                             not null,
    LicenseExpiration    date,
    InsuranceExpiration  date,
    VehicleRegExpiration date,
    DrugTestExpiration   date,
    BackgroundExpiration date,
    MvrExpiration        date,
    CaseSafeId           varchar(100)                     not null,
    FirstName            varchar(100)                     not null,
    LastName             varchar(100)                     not null,
    Cell                 varchar(100),
    Email                varchar(100)                     not null,
    DriversLicense       varchar(100),
    StateIssued          varchar(100),
    Street               varchar(100),
    City                 varchar(100),
    State                varchar(100),
    Zip                  varchar(100)
)
go

create table FlexDetail
(
    Id               int identity
        constraint PK_FlexDetail
            primary key
                with (fillfactor = 90),
    FlexId           int                                        not null,
    SentToIcm        bit
        constraint DF_FlexDetail_SentToIcm default 0            not null,
    CreationDate     datetime
        constraint DF_FlexDetail_CreationDate default getdate() not null,
    ProcessDate      datetime,
    DocumentType     varchar                                    not null,
    DocumentName     varchar(250)                               not null,
    FullDocumentPath varchar(250)                               not null,
    Note             varchar(250)
)
go

create table ICNOTICE
(
    ID       int identity
        constraint PK_ICNOTICE
            primary key,
    CLIENT   varchar(100),
    FNAME    varchar(100),
    LNAME    varchar(100),
    ADDRESS1 varchar(100),
    ADDRESS2 varchar(100),
    CITY     varchar(100),
    STATE    varchar(100),
    ZIP      varchar(100)
)
go

create table IC_ACTIVITY
(
    THEMONTH varchar(50)  not null,
    CLIENTID int          not null,
    NAME     varchar(200) not null,
    ID       int          not null,
    TYPE     varchar(50)  not null
)
go

create table IMPORT
(
    ID         int,
    TYPE       int,
    COMPANYID  int,
    CLIENT     varchar(200),
    CHECK_DATE datetime,
    ICNAME     varchar(200)
)
go

create table InsuranceAppClients
(
    Id           int identity
        constraint PK_InsuranceAppClients
            primary key
                with (fillfactor = 90),
    Done         bit
        constraint DF_InsuranceAppClients_Done default 0                 not null,
    CreationDate datetime
        constraint DF_InsuranceAppClients_CreationDate default getdate() not null,
    DoneDate     datetime,
    ClientId     int                                                     not null
)
go

create table InsuranceAppDeductions
(
    Id                 int identity
        constraint PK_InsuranceAppDeductions
            primary key
                with (fillfactor = 90),
    Done               bit
        constraint DF_InsuranceAppDeductions_Done default 0                 not null,
    CreationDate       datetime
        constraint DF_InsuranceAppDeductions_CreationDate default getdate() not null,
    DoneDate           datetime,
    ICDeductionId      int
        constraint DF_InsuranceAppDeductions_ICDeductionId default 0        not null,
    ClientId           int                                                  not null,
    ClientDeductionId  int                                                  not null,
    ExposureElectionId uniqueidentifier                                     not null,
    InsuranceClientId  uniqueidentifier                                     not null,
    InsuranceProductId uniqueidentifier                                     not null,
    InsuredId          uniqueidentifier                                     not null,
    Amount             money                                                not null,
    Minimum            money                                                not null,
    Maximum            money                                                not null,
    Name               varchar(50)                                          not null,
    Tags               varchar(100),
    Type               varchar(50)                                          not null,
    PendingElectionId  uniqueidentifier,
    pricingOptionId    uniqueidentifier,
    externalId         uniqueidentifier
)
go

create index IX_InsuranceAppDeductions_done_cliid_cover1
    on InsuranceAppDeductions (Done, ClientId) include (Id, CreationDate, DoneDate, ICDeductionId, ClientDeductionId,
                                                        ExposureElectionId, InsuranceClientId, InsuranceProductId,
                                                        InsuredId, Amount, Minimum, Maximum, Name, Tags, Type)
    with (fillfactor = 90)
go

create index IX_InsuranceAppDeductions_extid_icdedid
    on InsuranceAppDeductions (externalId, ICDeductionId)
    with (fillfactor = 90)
go

create index IX_InsAppDed_done_cliid_incl1
    on InsuranceAppDeductions (Done, ClientId) include (Id, CreationDate, DoneDate, ICDeductionId, ClientDeductionId,
                                                        ExposureElectionId, InsuranceClientId, InsuranceProductId,
                                                        InsuredId, Amount, Minimum, Maximum, Name, Tags, Type,
                                                        PendingElectionId, pricingOptionId, externalId)
    with (fillfactor = 90)
go

create index IX_InsuranceAppDeductions_insid_cover1
    on InsuranceAppDeductions (InsuredId) include (Id, Done, CreationDate, DoneDate, ICDeductionId, ClientId,
                                                   ClientDeductionId, ExposureElectionId, InsuranceClientId,
                                                   InsuranceProductId, Amount, Minimum, Maximum, Name, Tags, Type,
                                                   PendingElectionId, pricingOptionId, externalId)
    with (fillfactor = 90)
go

create table InsuranceAppReport
(
    Id                   int identity
        constraint PK_InsuranceAppReport
            primary key
                with (fillfactor = 90),
    Exception            int
        constraint DF_InsuranceAppReport_Exception default 0 not null,
    ExceptionDate        datetime,
    client_name          varchar(50),
    icm_numeric_id       int,
    first_name           varchar(50),
    last_name            varchar(50),
    Email                varchar(100),
    Finished             datetime,
    enrollment_id        varchar(40),
    contractor_guid      varchar(40),
    InsuredId            varchar(40),
    pending_election_id  varchar(40),
    last_settlement_date datetime,
    ici                  int,
    stm                  int
)
go

create table InsuranceAppTerms
(
    Id                 int identity
        constraint PK_InsuranceAppTerms
            primary key
                with (fillfactor = 90),
    CreationDate       datetime
        constraint DF_InsuranceAppTerms_CreationDate default getdate() not null,
    ClientId           int                                             not null,
    ClientDeductionId  int                                             not null,
    ExposureElectionId uniqueidentifier                                not null,
    InsuranceClientId  uniqueidentifier                                not null,
    InsuranceProductId uniqueidentifier                                not null,
    InsuredId          uniqueidentifier                                not null,
    PendingElectionId  uniqueidentifier,
    pricingOptionId    uniqueidentifier,
    externalId         uniqueidentifier
)
go

create table InsuranceDeductionQueue
(
    Id            int identity
        constraint PK_InsuranceDeductionQueue
            primary key
                with (fillfactor = 90),
    Processed     bit
        constraint DF_InsuranceDeductionQueue_Processed default 0           not null,
    DeductionId   int                                                       not null,
    StmClientId   int                                                       not null,
    Status        varchar(10)                                               not null,
    InsertedDate  datetime
        constraint DF_InsuranceDeductionQueue_Inserted_At default getdate() not null,
    ProcessedDate datetime,
    TriggeredBy   varchar(50),
    ContractorId  uniqueidentifier                                          not null,
    InsuredId     uniqueidentifier                                          not null
)
go

create index IX_InsuranceDeductionQueue_insrtdt_incl_dedid
    on InsuranceDeductionQueue (InsertedDate) include (DeductionId)
    with (fillfactor = 90)
go

create index IX_InsuranceDeductionQueue_procsd_incl1
    on InsuranceDeductionQueue (Processed) include (Id, DeductionId, StmClientId, Status, InsertedDate, ProcessedDate,
                                                    TriggeredBy, ContractorId, InsuredId)
    with (fillfactor = 90)
go

create index IX_InsuranceDeductionQueue_dedid_insdt
    on InsuranceDeductionQueue (DeductionId, InsertedDate)
    with (fillfactor = 90)
go

create table LaserShip_Import
(
    Id           int identity
        constraint PK_LaserShip_Import
            primary key
                with (fillfactor = 90),
    ExternalId   int                                                  not null,
    CreationDate datetime
        constraint DF_LaserShip_Import_CreationDate default getdate() not null,
    StartDate    datetime,
    EndDate      datetime,
    DOB          datetime,
    Region       varchar(50)                                          not null,
    Business     varchar(100),
    FirstName    varchar(100),
    LastName     varchar(100),
    Address      varchar(100),
    Address2     varchar(100),
    City         varchar(100),
    State        varchar(50),
    Zip          varchar(50),
    Phone        varchar(50),
    Email        varchar(100),
    Locations    varchar(200),
    EIN          varchar(50),
    SSN          varchar(50),
    Results      varchar(250),
    Workflow     varchar(50)
)
go

create table LaserShip_ImportDetail
(
    Id                int identity
        constraint PK_LaserShip_ImportDetail
            primary key
                with (fillfactor = 90),
    LaserShipImportId int                                                   not null
        constraint FK_LaserShip_ImportDetail_LaserShip_Import
            references LaserShip_Import,
    CreationDate      datetime
        constraint DF_LaserShip_ImportDetail_CreationDate default getdate() not null,
    Location          varchar(50)                                           not null,
    enrollment_id     uniqueidentifier                                      not null,
    invitation_url    varchar(500)                                          not null
)
go

create table LaserShip_LocationCodes
(
    Id             int identity
        constraint PK_LaserShip_LocationCodes
            primary key
                with (fillfactor = 90),
    CreationDate   datetime
        constraint DF_LaserShip_LocationCodes_CreationDate default getdate() not null,
    Location       varchar(50)                                               not null,
    WorkflowName   varchar(50)                                               not null,
    ActivationCode varchar(50)                                               not null,
    LocationId     int
        constraint DF_LaserShip_LocationCodes_LocationId default 0           not null
)
go

create table ONE
(
    Identifier         float,
    LNAME              nvarchar(255),
    FNAME              nvarchar(255),
    M#I#               nvarchar(255),
    [SS #]             nvarchar(255),
    DOB                datetime,
    [M/F]              nvarchar(255),
    Address1           nvarchar(255),
    Address2           nvarchar(255),
    City               nvarchar(255),
    State              nvarchar(255),
    Zip                nvarchar(255),
    [Phone #]          nvarchar(255),
    [Eff# Date]        datetime,
    [Contract Carrier] nvarchar(255),
    [Class (C,T)]      nvarchar(255),
    Schedule           datetime,
    Gross              nvarchar(255)
)
go

create table PartnerDisbursements
(
    Id                  int identity
        constraint PK_PartnerDisbursements
            primary key
                with (fillfactor = 90),
    DisbursementId      int                                               not null,
    companyId           int                                               not null,
    Processed           bit
        constraint DF_PartnerDisbursements_Processed default 0            not null,
    client_guid         uniqueidentifier                                  not null,
    partnerContractorId uniqueidentifier                                  not null,
    DisbursementGuid    uniqueidentifier                                  not null,
    CreationDate        datetime
        constraint DF_PartnerDisbursements_CreationDate default getdate() not null,
    ProcessedOn         datetime,
    Status              varchar(200)
        constraint DF_PartnerDisbursements_Status default '',
    email               varchar(200)
        constraint DF_PartnerDisbursements_email default ''               not null
)
go

create table ProfitCenters
(
    ProfitCenter varchar(50),
    VP           varchar(50)
)
go

create table RXO_PROCESSING_QUEUE
(
    ID                bigint identity
        primary key
            with (fillfactor = 90),
    CLIENT_ID         int                        not null,
    CHECK_DATE        datetime                   not null,
    PROCESSING_TYPE   int                        not null,
    PROCESSING_STATUS int                        not null,
    CREATED_DATE      datetime default getdate() not null,
    CREATED_BY        int      default 1         not null
)
go

create table RXO_PROCESSING_LOG
(
    ID                      bigint identity
        primary key
            with (fillfactor = 90),
    RXO_PROCESSING_QUEUE_ID bigint
        constraint FK_RXOProcessingLog_RXOProcessingQueue
            references RXO_PROCESSING_QUEUE,
    LOG_TEXT                nvarchar(max),
    CREATED_DATE            datetime default getdate() not null
)
go

create table THREEPDXML
(
    ID           int identity
        constraint PK_THREEPDXML
            primary key,
    WTYPE        int                                            not null,
    CREATIONDATE datetime
        constraint DF_THREEPDXML_CREATIONDATE default getdate() not null,
    XMLFILE      varchar(8000)                                  not null
)
go

create table TRUSTGOD
(
    id      int identity,
    XMLFILE text not null
)
go

create table TSA_EXCLUSIONS_FOR_NOV_2016
(
    ID int not null
)
go

create table UPDATED
(
    ID       int identity
        constraint PK_UPDATED
            primary key,
    SSN      nvarchar(255) not null,
    LOCATION nvarchar(255) not null,
    FILENAME nvarchar(255) not null
)
go

create table VENDORS
(
    ID       int identity,
    MID      int,
    VENDORID nvarchar(255),
    CCNUM    nvarchar(255),
    NAME     nvarchar(255),
    AMOUNT   money,
    IDNUM    nvarchar(255)
)
go

exec sp_addextendedproperty 'AlternateBackShade', N'100', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'AlternateBackThemeColorIndex', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'AlternateBackTint', N'100', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'Attributes', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'BackShade', N'100', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'BackTint', N'100', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'DatasheetForeThemeColorIndex', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'DatasheetGridlinesThemeColorIndex', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'DateCreated', N'10/24/2013 2:19:01 PM', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'DisplayViewsOnSharePointSite', N'1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'FilterOnLoad', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'HideNewField', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'LastUpdated', N'4/7/2014 9:02:04 AM', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'MS_DefaultView', N'2', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'MS_OrderByOn', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'MS_Orientation', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'Name', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'OrderByOnLoad', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'PublishToWeb', N'1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'ReadOnlyWhenDisconnected', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'RecordCount', N'698', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'ThemeFontIndex', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'TotalsRow', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'Updatable', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS'
go

exec sp_addextendedproperty 'AggregateType', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'AllowZeroLength', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'AppendOnly', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'Attributes', N'17', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'CollatingOrder', N'1033', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'ColumnHidden', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'ColumnOrder', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'ColumnWidth', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'CurrencyLCID', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'DataUpdatable', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'GUID', N'????????', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'Name', N'ID', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'OrdinalPosition', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'Required', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'ResultType', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'Size', N'4', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'SourceField', N'ID', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'SourceTable', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'TextAlign', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'Type', N'4', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'ID'
go

exec sp_addextendedproperty 'AggregateType', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'AllowZeroLength', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'AppendOnly', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'Attributes', N'1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'CollatingOrder', N'1033', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'ColumnHidden', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'ColumnOrder', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'ColumnWidth', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'CurrencyLCID', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'DataUpdatable', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'GUID', N'????????', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'MS_DecimalPlaces', N'255', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'MS_DisplayControl', N'109', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'Name', N'MID', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'OrdinalPosition', N'1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'Required', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'ResultType', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'Size', N'4', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'SourceField', N'MID', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'SourceTable', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'TextAlign', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'Type', N'4', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'MID'
go

exec sp_addextendedproperty 'AggregateType', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'AllowZeroLength', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'AppendOnly', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'Attributes', N'2', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'CollatingOrder', N'1033', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'ColumnHidden', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'ColumnOrder', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'ColumnWidth', N'3345', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'CurrencyLCID', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'DataUpdatable', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'GUID', N'????????', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'MS_DisplayControl', N'109', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'MS_IMEMode', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'MS_IMESentMode', N'3', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'Name', N'VENDORID', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'OrdinalPosition', N'2', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'Required', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'ResultType', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'Size', N'255', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'SourceField', N'VENDORID', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'SourceTable', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'TextAlign', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'Type', N'10', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'UnicodeCompression', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'VENDORID'
go

exec sp_addextendedproperty 'AggregateType', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'AllowZeroLength', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'AppendOnly', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'Attributes', N'2', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'CollatingOrder', N'1033', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'ColumnHidden', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'ColumnOrder', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'ColumnWidth', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'CurrencyLCID', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'DataUpdatable', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'GUID', N'????????', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'MS_DisplayControl', N'109', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'MS_Format', N'@', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'MS_IMEMode', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'MS_IMESentMode', N'3', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'Name', N'CCNUM', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'OrdinalPosition', N'3', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'Required', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'ResultType', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'Size', N'255', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'SourceField', N'CCNUM', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'SourceTable', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'TextAlign', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'Type', N'10', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'UnicodeCompression', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'CCNUM'
go

exec sp_addextendedproperty 'AggregateType', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'AllowZeroLength', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'AppendOnly', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'Attributes', N'2', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'CollatingOrder', N'1033', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'ColumnHidden', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'ColumnOrder', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'ColumnWidth', N'3705', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'CurrencyLCID', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'DataUpdatable', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'GUID', N'????????', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'MS_DisplayControl', N'109', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'MS_Format', N'@', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'MS_IMEMode', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'MS_IMESentMode', N'3', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'Name', N'NAME', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'OrdinalPosition', N'4', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'Required', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'ResultType', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'Size', N'255', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'SourceField', N'NAME', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'SourceTable', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'TextAlign', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'Type', N'10', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'UnicodeCompression', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'NAME'
go

exec sp_addextendedproperty 'AggregateType', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'AllowZeroLength', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'AppendOnly', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'Attributes', N'2', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'CollatingOrder', N'1033', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'ColumnHidden', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'ColumnOrder', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'ColumnWidth', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'CurrencyLCID', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'DataUpdatable', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'GUID', N'????????', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'MS_DecimalPlaces', N'255', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'MS_Format', N'$#,##0.00', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'Name', N'AMOUNT', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'OrdinalPosition', N'5', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'Required', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'ResultType', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'Size', N'8', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'SourceField', N'AMOUNT', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'SourceTable', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'TextAlign', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'Type', N'5', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'AMOUNT'
go

exec sp_addextendedproperty 'AggregateType', N'-1', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'AllowZeroLength', N'True', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'AppendOnly', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'Attributes', N'2', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'CollatingOrder', N'1033', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'ColumnHidden', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'ColumnOrder', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'ColumnWidth', N'3075', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'CurrencyLCID', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'DataUpdatable', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'GUID', N'????????', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'MS_DisplayControl', N'109', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'MS_IMEMode', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'MS_IMESentMode', N'3', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'Name', N'IDNUM', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'OrdinalPosition', N'6', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'Required', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'ResultType', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'Size', N'255', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'SourceField', N'IDNUM', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'SourceTable', N'VENDORS', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'TextAlign', N'0', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'Type', N'10', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

exec sp_addextendedproperty 'UnicodeCompression', N'False', 'SCHEMA', 'dbo', 'TABLE', 'VENDORS', 'COLUMN', 'IDNUM'
go

create index CCNUM
    on VENDORS (CCNUM)
go

create unique index ID
    on VENDORS (ID)
go

create index IDNUM
    on VENDORS (IDNUM)
go

create index MID
    on VENDORS (MID)
go

create index VENDORID
    on VENDORS (VENDORID)
go

create table WebServiceLog
(
    ID           int identity
        constraint PK_WebServiceLog
            primary key,
    EID          int,
    ClientID     int,
    LID          int,
    ICName       varchar(100)                                      not null,
    Process      varchar(100)                                      not null,
    Method       varchar(100)                                      not null,
    Description  varchar(200)                                      not null,
    CreationDate datetime
        constraint DF_WebServiceLog_CreationDate default getdate() not null
)
go

create index IX_WebServiceLog_eid_crdt_id
    on WebServiceLog (EID, CreationDate, ID)
    with (fillfactor = 90)
go

create index IX_WebServiceLog_eid_incl1
    on WebServiceLog (EID) include (ID, Process, Method, Description, CreationDate)
    with (fillfactor = 90)
go

create table XPO_ROLL_ME_BACK1
(
    ID int identity
)
go

create table XPO_ROLL_ME_BACK2
(
    ID int identity
)
go

create table __EFMigrationsHistory
(
    MigrationId    nvarchar(150) not null
        constraint PK___EFMigrationsHistory
            primary key,
    ProductVersion nvarchar(32)  not null
)
go

create table __sproc_audit
(
    sproc_name        sysname not null,
    sproc_code        varchar(max),
    sproc_code_search varchar(max)
)
go

create table __tbl_CHECKS_HISTORY_20180808
(
    ID                     int      not null,
    IMPORT                 int      not null,
    QUE                    int      not null,
    DD                     int      not null,
    PP                     int      not null,
    PPVOID                 int      not null,
    RVOID                  int      not null,
    RNUM                   int      not null,
    RCLIENT                int      not null,
    TYPE                   int      not null,
    PAYPERIOD              int      not null,
    INVOICEID              int      not null,
    CHECK_DATE             datetime not null,
    VOID_DATE              datetime,
    CHCK                   int      not null,
    AMT                    money    not null,
    CREATIONDATE           datetime not null,
    BANKID                 int      not null,
    CLIENTID               int      not null,
    acctid                 int      not null,
    ICID                   int      not null,
    ROLLUPID               int      not null,
    id3rdParty             int,
    memo                   varchar(50),
    VOID                   int      not null,
    SUSPEND                int      not null,
    RECONCILE              int      not null,
    RECONCILEDATE          datetime,
    RECONCILESTATEMENTDATE datetime,
    RECONCILEUSER          int      not null,
    ManifestId             int      not null,
    HeldFund               int      not null,
    HeldFundDate           datetime,
    ReleaseFund            int      not null,
    ReleaseFundDate        datetime,
    settlement_id          uniqueidentifier
)
go

create table __tbl_CHECK_ITEM_HISTORY_20180808
(
    ID      int          not null,
    IDID    int          not null,
    CHECKID int          not null,
    HEADER  varchar(50)  not null,
    DESCR   varchar(100) not null,
    AMT     money        not null
)
go

create table __tbl_TRANSACTIONS_HISTORY_20180808
(
    ID                int          not null,
    EQXTAX            int          not null,
    INSCARDBATCH      int          not null,
    DODEDUCTION       int          not null,
    VOID              int          not null,
    TYPE              int          not null,
    USED              int          not null,
    UID               int          not null,
    CLIENTID          int          not null,
    BANKID            int          not null,
    ICID              int          not null,
    ROLLUPID          int          not null,
    MASTERDEDUCTIONID int          not null,
    ICDEDUCTIONID     int          not null,
    INVOICEID         int          not null,
    CLIENTASVENDOR    int          not null,
    CHECKDATE         datetime     not null,
    PAYPERIOD         int,
    IMPORTDETAILID    int,
    CREATIONDATE      datetime     not null,
    AMT               money        not null,
    DESCR             varchar(100) not null,
    DD                int          not null,
    settlement_id     uniqueidentifier
)
go

create table a_ClientInvoicingDetails_802_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_803_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_804_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_805_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_806_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_807_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_808_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_809_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table a_ClientInvoicingDetails_810_keepfor30days
(
    Id           int not null,
    syncdate     datetime,
    rollbackdate datetime
)
go

create table ach_credit_files
(
    id          bigint identity
        constraint PK_ach_credit_files
            primary key,
    created_by  bigint        not null,
    created_on  datetime2     not null,
    modified_by bigint        not null,
    modified_on datetime2     not null,
    name        nvarchar(255) not null,
    amount      money         not null,
    contents    nvarchar(max) not null
)
go

create table ach_credit_file_invoices
(
    id                 bigint identity
        constraint PK_ach_credit_file_invoices
            primary key,
    created_by         bigint    not null,
    created_on         datetime2 not null,
    modified_by        bigint    not null,
    modified_on        datetime2 not null,
    ach_credit_file_id bigint    not null
        constraint FK_ach_credit_file_invoices_ach_credit_files_ach_credit_file_id
            references ach_credit_files
            on delete cascade,
    invoice_id         bigint    not null,
    amount             money     not null
)
go

create index IX_ach_credit_file_invoices_ach_credit_file_id
    on ach_credit_file_invoices (ach_credit_file_id)
go

create table ach_debit_files
(
    id          bigint identity
        constraint PK_ach_debit_files
            primary key,
    amount      money         not null,
    contents    nvarchar(max) not null,
    created_by  bigint        not null,
    created_on  datetime2     not null,
    modified_by bigint        not null,
    modified_on datetime2     not null,
    name        nvarchar(255) not null,
    payment_id  bigint
)
go

create table ach_debit_file_payments
(
    id                bigint identity
        constraint PK_ach_debit_file_payments
            primary key,
    ach_debit_file_id bigint    not null
        constraint FK_ach_debit_file_payments_ach_debit_files_ach_debit_file_id
            references ach_debit_files
            on delete cascade,
    amount            money     not null,
    created_by        bigint    not null,
    created_on        datetime2 not null,
    invoice_id        bigint    not null,
    modified_by       bigint    not null,
    modified_on       datetime2 not null,
    payment_id        bigint    not null
)
go

create table backup_ras_ic_deductions
(
    ID                 int identity,
    SYSTEM             int         not null,
    UID                int         not null,
    MODIFYDATE         datetime    not null,
    CREATIONDATE       datetime    not null,
    CLIENTID           int         not null,
    ICID               int         not null,
    ICID_ROLLIN        int         not null,
    CLIENTDEDUCTIONID  int         not null,
    SUSPEND            int         not null,
    AUDIT              int         not null,
    AMOUNT             money       not null,
    VENDERID           varchar(50) not null,
    STATUS             int         not null,
    DURATION_TYPE      int         not null,
    NUMPAYMENTS        int         not null,
    ORIGINAL_AMT       money       not null,
    BALANCE            money       not null,
    REFERENCE1         varchar(50),
    IMMEDIATEREQUEST   varchar(50) not null,
    ESERVID            int,
    PROGRAMREFERENCE   varchar(50),
    ABEDocID           int         not null,
    ChildSupport       int         not null,
    CaseNumber         varchar(50),
    CaseNumberOverride varchar(50),
    FIPS               varchar(50)
)
go

create table bank_account_types
(
    id                            bigint identity (0, 1)
        constraint [PK_dbo.bank_account_types]
            primary key,
    name                          varchar(20) not null,
    nacha_class_code              nvarchar(3),
    nacha_transaction_code_credit int
)
go

create table contractor_guid_create_queue
(
    id            int identity
        constraint PK_contractor_guid_create_queue
            primary key,
    ic_id         int not null,
    processed_on  datetime,
    status        nvarchar(200),
    enrollment_id uniqueidentifier
)
go

create index IX_cont_guid_cr_q_procon_incl_icid
    on contractor_guid_create_queue (processed_on) include (ic_id)
    with (fillfactor = 90)
go

create index IX_contractor_guid_create_queue_icid
    on contractor_guid_create_queue (ic_id)
    with (fillfactor = 90)
go

create table contractor_guid_update_queue
(
    id           int identity
        constraint PK_contractor_guid_update_queue
            primary key,
    ic_id        int not null,
    processed_on datetime,
    status       nvarchar(200)
)
go

create index IX_contractor_guid_update_queue_procsdon
    on contractor_guid_update_queue (processed_on)
    with (fillfactor = 90)
go

create table crossover_fee_schedules
(
    id               bigint identity
        constraint [PK_dbo.crossover_fee_schedules]
            primary key,
    created_by       bigint   not null,
    created_on       datetime not null,
    modified_by      bigint   not null,
    modified_on      datetime not null,
    crossover_fee_id bigint   not null,
    amount           money    not null,
    threshold        money    not null
)
go

create table crossover_fees
(
    id                            bigint identity
        constraint [PK_dbo.crossover_fees]
            primary key,
    created_by                    bigint   not null,
    created_on                    datetime not null,
    modified_by                   bigint   not null,
    modified_on                   datetime not null,
    home_client_id                bigint   not null,
    crossover_client_id           bigint   not null,
    crossover_client_deduction_id bigint   not null
)
go

create table disbursement_batches
(
    id          bigint identity (107000000, 1)
        constraint PK_disbursement_batches
            primary key,
    created_by  bigint       not null,
    created_on  datetime2    not null,
    modified_by bigint       not null,
    modified_on datetime2    not null,
    status      nvarchar(20) not null,
    amount      money        not null,
    org_type    varchar(20)
)
go

create table disbursement_types
(
    id          bigint identity (0, 1)
        constraint PK_disbursement_types
            primary key,
    created_by  bigint    not null,
    created_on  datetime2 not null,
    modified_by bigint    not null,
    modified_on datetime2 not null,
    name        nvarchar(20),
    status      nvarchar(20)
)
go

create table disbursement_batch_items
(
    id                    bigint identity (108000000, 1)
        constraint PK_disbursement_batch_items
            primary key,
    created_by            bigint            not null,
    created_on            datetime2         not null,
    modified_by           bigint            not null,
    modified_on           datetime2         not null,
    disbursement_batch_id bigint            not null
        constraint FK_disbursement_batch_items_disbursement_batches_disbursement_batch_id
            references disbursement_batches
            on delete cascade,
    disbursement_type_id  bigint            not null
        constraint FK_disbursement_batch_items_disbursement_type_id
            references disbursement_types,
    status                nvarchar(20)      not null,
    amount                money             not null,
    file_name             nvarchar(255),
    file_contents         nvarchar(max),
    amount_ccd            money default 0.0 not null,
    amount_ppd            money default 0.0 not null,
    file_contents_ccd     nvarchar(max),
    file_contents_ppd     nvarchar(max)
)
go

create index IX_disbursement_batch_items_disbursement_batch_id
    on disbursement_batch_items (disbursement_batch_id)
go

create table disbursements
(
    id                         bigint identity (300000000, 1)
        constraint PK_disbursements
            primary key,
    created_by                 bigint       not null,
    created_on                 datetime2    not null,
    modified_by                bigint       not null,
    modified_on                datetime2    not null,
    disbursement_batch_item_id bigint       not null
        constraint FK_disbursements_disbursement_batch_items_disbursement_batch_item_id
            references disbursement_batch_items
            on delete cascade,
    disbursement_type_id       bigint       not null
        constraint FK_disbursements_disbursement_type_id
            references disbursement_types,
    check_id                   int          not null,
    status                     nvarchar(20) not null,
    amount                     money        not null
)
go

create index IX_disbursements_disbursement_batch_item_id
    on disbursements (disbursement_batch_item_id)
go

create table dtproperties
(
    id       int identity,
    objectid int,
    property varchar(64)   not null,
    value    varchar(255),
    uvalue   nvarchar(255),
    lvalue   image,
    version  int default 0 not null,
    constraint pk_dtproperties
        primary key (id, property)
)
go

grant delete, insert, references, select, update on dtproperties to [public]
go

create table group_members
(
    id          bigint identity
        constraint [PK_dbo.group_members]
            primary key,
    created_by  bigint   not null,
    created_on  datetime not null,
    modified_by bigint   not null,
    modified_on datetime not null,
    group_id    bigint   not null,
    client_id   bigint   not null
)
go

create table groups
(
    id          bigint identity
        constraint [PK_dbo.groups]
            primary key,
    created_by  bigint        not null,
    created_on  datetime      not null,
    modified_by bigint        not null,
    modified_on datetime      not null,
    name        nvarchar(100) not null,
    type        nvarchar(100) not null
)
go

create table ic_home_client_audit
(
    id          bigint identity
        constraint [PK_dbo.ic_home_client_audit]
            primary key,
    ic_id       int      not null,
    modified_by bigint   not null,
    modified_on datetime not null,
    type        varchar(6),
    old_value   bigint,
    new_value   bigint
)
go

create table insurance_gap_data_for_recon
(
    icid                     int      not null,
    sign_date                datetime not null,
    checkdate                datetime not null,
    Insurance_Processing_Fee money,
    Cargo_Insurance          money
)
go

create table insurance_policies
(
    id                     bigint identity (106000000, 1)
        constraint [PK_dbo.insurance_policies]
            primary key,
    created_by             bigint                                         not null,
    created_on             datetime                                       not null,
    modified_by            bigint                                         not null,
    modified_on            datetime                                       not null,
    insurer_id             bigint,
    broker_id              bigint,
    policy_number          nvarchar(200)                                  not null,
    name                   nvarchar(200)                                  not null,
    master_deduction_id    int,
    remit_from_schedule    bit                                            not null,
    daily_remit_amount     money                                          not null,
    weekly_remit_amount    money                                          not null,
    biweekly_remit_amount  money                                          not null,
    bimonthly_remit_amount money                                          not null,
    monthly_remit_amount   money                                          not null,
    weekly_remit_amount_pt money
        constraint DF_insurance_policies_weekly_remit_amount_pt default 0 not null,
    policy_file_path       varchar(200)
        constraint DF_insurance_policies_policy_file_path default ''      not null,
    card_file_path         varchar(200)
        constraint DF_insurance_policies_card_file_path default ''        not null
)
go

create table invoice_items
(
    id                     bigint identity (103000000, 1)
        constraint [PK_dbo.invoice_items]
            primary key
                with (fillfactor = 80),
    created_by             bigint        not null,
    created_on             datetime      not null,
    modified_by            bigint        not null,
    modified_on            datetime      not null,
    invoice_id             bigint        not null,
    item_id                bigint        not null,
    description            nvarchar(200) not null,
    legacy_invoice_item_id bigint
)
go

grant delete, insert, select, update on invoice_items to receivablesmgr_uat
go

create table invoice_types
(
    id          bigint identity (0, 1)
        constraint [PK_dbo.invoice_types]
            primary key,
    created_by  bigint        not null,
    created_on  datetime      not null,
    modified_by bigint        not null,
    modified_on datetime      not null,
    name        nvarchar(100) not null
)
go

create table invoices
(
    id                bigint identity
        constraint [PK_dbo.invoices]
            primary key
                with (fillfactor = 80),
    created_by        bigint   not null,
    created_on        datetime not null,
    modified_by       bigint   not null,
    modified_on       datetime not null,
    from_org_id       bigint   not null,
    to_org_id         bigint   not null,
    amount            money    not null,
    balance           money    not null,
    voided_on         datetime,
    voided_by         bigint,
    legacy_invoice_id bigint
)
go

grant delete, insert, select, update on invoices to receivablesmgr_uat
go

create table invoices__payments
(
    id                bigint identity (102000000, 1)
        constraint [PK_dbo.invoices__payments]
            primary key,
    created_by        bigint   not null,
    created_on        datetime not null,
    modified_by       bigint   not null,
    modified_on       datetime not null,
    invoice_id        bigint   not null,
    payment_id        bigint   not null,
    applied_on        date     not null,
    amount            money    not null,
    legacy_payment_id bigint
)
go

grant delete, insert, select, update on invoices__payments to receivablesmgr_uat
go

create table manifest_line_items
(
    id           int identity
        constraint pk_manifest_line_items
            primary key
                with (fillfactor = 90),
    type         int                                                     not null,
    creationdate datetime
        constraint df_manifest_line_items_creationdate default getdate() not null,
    field_name   varchar(100)                                            not null,
    data_type    varchar(100)                                            not null
)
go

exec sp_addextendedproperty 'MS_Description', '-1=Expense, 1=Commission', 'SCHEMA', 'dbo', 'TABLE',
     'manifest_line_items', 'COLUMN', 'type'
go

create table optima_clientspecificid_map
(
    source_clientspecificid varchar(50),
    target_clientspecificid varchar(50)
)
go

create table optima_ic_location_map
(
    ic_id              int,
    target_location_id int
)
go

create table optima_location_map
(
    source_location_id int,
    target_location_id int
)
go

create table optima_xref_ic_locations
(
    source_id int,
    target_id int,
    notes     varchar(100)
)
go

create table optima_xref_ics
(
    source_id int,
    target_id int,
    notes     varchar(100)
)
go

create table optima_xref_rollups
(
    source_id int,
    target_id int,
    notes     varchar(100)
)
go

create table orgs
(
    id               bigint identity (100000000, 1)
        constraint [PK_dbo.orgs]
            primary key
                with (fillfactor = 80),
    created_by       bigint                           not null,
    created_on       datetime                         not null,
    modified_by      bigint                           not null,
    modified_on      datetime                         not null,
    name             nvarchar(200)                    not null,
    is_house_account bit
        constraint DF_orgs_is_house_account default 0 not null
)
go

grant select on orgs to receivablesmgr_uat
go

create table payments
(
    id               bigint identity (101000000, 1)
        constraint [PK_dbo.payments]
            primary key
                with (fillfactor = 80),
    created_by       bigint       not null,
    created_on       datetime     not null,
    modified_by      bigint       not null,
    modified_on      datetime     not null,
    org_id           bigint,
    type             nvarchar(20) not null,
    amount           money        not null,
    unapplied_amount money        not null,
    memo             nvarchar(500),
    received_on      date,
    imported         bit
        constraint DF_payments_imported default 0
)
go

create index IX_payments_orgid_incl_id
    on payments (org_id) include (id)
    with (fillfactor = 90)
go

create index IX_payments_orgid_incl_amt_rcdon
    on payments (org_id) include (amount, received_on)
    with (fillfactor = 90)
go

grant delete, insert, select, update on payments to receivablesmgr_uat
go

create table premium_offsets
(
    id                   bigint identity (250000000, 1)
        constraint [PK_dbo.premium_offsets]
            primary key,
    premium_id           bigint not null,
    offset_by_premium_id bigint not null,
    amount               money  not null
)
go

create index IX_premium_offsets_prmid
    on premium_offsets (premium_id)
    with (fillfactor = 90)
go

create table premiums
(
    id                  bigint identity (200000000, 1)
        constraint [PK_dbo.premiums]
            primary key,
    program_id          bigint not null,
    temp_transaction_id bigint not null,
    transaction_id      bigint,
    default_amount      money  not null,
    amount              money  not null,
    week_start          date   not null
)
go

create index premiums_temp_transaction_id
    on premiums (temp_transaction_id)
go

create index IX_premiums_transid_wkstart_incl1
    on premiums (transaction_id, week_start) include (id, program_id, temp_transaction_id, default_amount, amount)
    with (fillfactor = 90)
go

create index IX_premiums_week_start_cover_1
    on premiums (week_start) include (id, program_id, temp_transaction_id, transaction_id, default_amount, amount)
    with (fillfactor = 100)
go

create table program_types
(
    id          bigint identity (104000000, 1)
        constraint [PK_dbo.program_types]
            primary key,
    created_by  bigint        not null,
    created_on  datetime      not null,
    modified_by bigint        not null,
    modified_on datetime      not null,
    name        nvarchar(200) not null
)
go

create table programs
(
    id                       bigint identity (105000000, 1)
        constraint [PK_dbo.programs]
            primary key,
    created_by               bigint        not null,
    created_on               datetime      not null,
    modified_by              bigint        not null,
    modified_on              datetime      not null,
    program_type_id          bigint        not null,
    insurance_policy_id      bigint,
    name                     nvarchar(200) not null,
    full_time_md_id          bigint,
    part_time_md_id          bigint,
    trucker_1_md_id          bigint,
    trucker_2_md_id          bigint,
    additional_driver_md_id  bigint,
    fee_schedule_md_id       bigint,
    minimum_processing_md_id bigint
)
go

create table reactivations
(
    id              bigint identity
        constraint PK_reactivations
            primary key,
    processed       bit
        constraint DF_reactivations_processed default 0          not null,
    deleted         bit
        constraint DF_reactivations_deleted default 0            not null,
    clientid        int                                          not null,
    icid            int                                          not null,
    created_on      datetime
        constraint DF_reactivations_created_on default getdate() not null,
    processed_on    datetime,
    deleted_on      datetime,
    client_name     nvarchar(100)                                not null,
    ic_name         nvarchar(100)                                not null,
    ic_phone        nvarchar(100),
    ic_email        nvarchar(128),
    contractor_guid uniqueidentifier                             not null
)
go

create table reactivation_client_contacts
(
    id               bigint identity
        constraint PK_reactivation_contacts
            primary key,
    reactivation_id  bigint        not null
        constraint FK_reactivation_contacts_reactivations
            references reactivations,
    client_contactid int           not null,
    contact_name     nvarchar(100) not null,
    contact_email    nvarchar(128) not null
)
go

create index IX_reactivation_client_contacts_rctvnid_incl1
    on reactivation_client_contacts (reactivation_id) include (id, contact_name, contact_email)
    with (fillfactor = 90)
go

create table report_commissions
(
    id                         uniqueidentifier                         not null,
    amount                     money                                    not null,
    contractor_id              uniqueidentifier                         not null,
    external_id                varchar(50),
    settlement_id              uniqueidentifier                         not null,
    service_provided_on        datetime,
    commission_type_id         int                                      not null,
    status                     int,
    chassis                    varchar(250),
    container                  varchar(250),
    dropoff_location           varchar(250),
    pickup_location            varchar(250),
    work_performed_by_id       varchar(250),
    work_performed_by_name     varchar(250),
    description                varchar(250),
    dispatched_from            varchar(250),
    custom_date_field2         datetime,
    custom_date_field3         datetime,
    custom_date_field4         datetime,
    custom_date_field5         datetime,
    custom_field10             varchar(250),
    custom_field11             varchar(250),
    custom_field12             varchar(250),
    custom_field8              varchar(250),
    custom_field9              varchar(250),
    contractor_external_id     varchar(50),
    use_contractor_external_id bit                                      not null,
    CreationDate               datetime
        constraint DF_report_commissions_CreationDate default getdate() not null
)
go

create clustered index CI_report_commissions
    on report_commissions (settlement_id)
    with (fillfactor = 90)
go

create index IX_report_commissions
    on report_commissions (commission_type_id)
    with (fillfactor = 90)
go

create table report_deductions
(
    id                         uniqueidentifier                        not null,
    amount                     money                                   not null,
    contractor_id              uniqueidentifier                        not null,
    deduction_type_id          int                                     not null,
    external_id                varchar(50),
    settlement_id              uniqueidentifier                        not null,
    status                     int,
    chassis                    varchar(250),
    container                  varchar(250),
    dropoff_location           varchar(250),
    pickup_location            varchar(250),
    work_performed_by_id       varchar(250),
    work_performed_by_name     varchar(250),
    custom_date_field2         datetime,
    custom_date_field3         datetime,
    custom_date_field4         datetime,
    custom_date_field5         datetime,
    custom_field10             varchar(250),
    custom_field11             varchar(250),
    custom_field12             varchar(250),
    custom_field8              varchar(250),
    custom_field9              varchar(250),
    dispatched_from            varchar(250),
    service_provided_on        datetime,
    contractor_external_id     varchar(50),
    use_contractor_external_id bit                                     not null,
    CreationDate               datetime
        constraint DF_report_deductions_CreationDate default getdate() not null
)
go

create clustered index CI_report_deductions
    on report_deductions (settlement_id)
    with (fillfactor = 90)
go

create index IX_report_deductions
    on report_deductions (deduction_type_id)
    with (fillfactor = 90)
go

create table ryder
(
    id varchar(36) not null
)
go

create table ryder_ids
(
    settlement_id uniqueidentifier
)
go

create table settlement_batch
(
    ID                  int identity
        constraint PK_settlement_batch
            primary key
                with (fillfactor = 90),
    PROCESSED           int
        constraint DF_settlement_batch_PROCESSED default 0            not null,
    CLIENTID            int                                           not null,
    CREATIONDATE        datetime
        constraint DF_settlement_batch_CREATIONDATE default getdate() not null,
    settlement_id       uniqueidentifier                              not null,
    settlement_batch_id uniqueidentifier                              not null,
    invoice_id          int,
    posted_date         datetime,
    report              bit
        constraint DF_settlement_batch_report default 0               not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'settlement_batch', 'COLUMN',
     'PROCESSED'
go

create index IX_stm_batch_stm_batch_id_incl_id
    on settlement_batch (settlement_batch_id) include (ID)
    with (fillfactor = 90)
go

create index IX_stm_batch_pstdt_invcid
    on settlement_batch (posted_date, invoice_id)
    with (fillfactor = 90)
go

create index IX_settlement_batch_stmbtch_stmid_stmbtchid
    on settlement_batch (settlement_id, settlement_batch_id)
    with (fillfactor = 90)
go

create table settlement_contractor_invoicing
(
    Id                   int identity
        constraint PK_settlement_contractor_invoicing
            primary key
                with (fillfactor = 90),
    Method               bit
        constraint DF_settlement_contractor_invoicing_Method default 0               not null,
    Status               int
        constraint DF_settlement_contractor_invoicing_Active default 0               not null,
    IcmClientId          uniqueidentifier                                            not null,
    StmClientId          int,
    XApiKey              uniqueidentifier,
    IntegrationReference uniqueidentifier,
    CreationDate         datetime
        constraint DF_settlement_contractor_invoicing_CreationDate default getdate() not null,
    StartDate            datetime,
    EndDate              datetime,
    TableName            varchar(100),
    ClientName           varchar(100)
)
go

exec sp_addextendedproperty 'MS_Description', '0=ByDate, 1=ByReference', 'SCHEMA', 'dbo', 'TABLE',
     'settlement_contractor_invoicing', 'COLUMN', 'Method'
go

exec sp_addextendedproperty 'MS_Description', '0=Not Done, 1=Complete, 2=Running, Rollbacked=3', 'SCHEMA', 'dbo',
     'TABLE', 'settlement_contractor_invoicing', 'COLUMN', 'Status'
go

create table settlement_contractor_invoicing_reference
(
    Id                              int identity
        constraint PK_settlement_contractor_invoicing_reference
            primary key
                with (fillfactor = 90),
    SettlementContractorInvoicingId int                                                        not null
        constraint FK_settlement_contractor_invoicing_reference_settlement_contractor_invoicing
            references settlement_contractor_invoicing,
    CreationDate                    datetime
        constraint DF_settlement_contractor_invoicing_reference_CreationDate default getdate() not null,
    SubmitReference                 varchar(100)                                               not null
)
go

create table settlement_contractor_invoicing_settlementids
(
    Id                                 int identity
        constraint PK_settlement_contractor_invoicing_settlementids
            primary key
                with (fillfactor = 90),
    settlement_contractor_invoicing_id int                                                         not null
        constraint FK_settlement_contractor_invoicing_settlementids_settlement_contractor_invoicing
            references settlement_contractor_invoicing,
    SettlementId                       uniqueidentifier                                            not null,
    CreationDate                       datetime
        constraint DF_settlement_contractor_invoicing_settlementids_CreationDate default getdate() not null,
    PostDate                           datetime
)
go

create table settlement_contractor_invoicing_sync
(
    Id                                 int identity
        constraint PK_settlement_contractor_invoicing_sync
            primary key
                with (fillfactor = 90),
    settlement_contractor_invoicing_id int                                                not null
        constraint FK_settlement_contractor_invoicing_sync_settlement_contractor_invoicing
            references settlement_contractor_invoicing,
    IntegrationStatus                  int                                                not null,
    IntegrationReference               uniqueidentifier                                   not null,
    CreationDate                       datetime
        constraint DF_settlement_contractor_invoicing_sync_CreationDate default getdate() not null,
    SyncDate                           datetime,
    SyncTableName                      varchar(255)                                       not null
)
go

create table settlement_ids
(
    Id            int identity
        constraint PK_settlement_ids
            primary key
                with (fillfactor = 90),
    ClientId      int                                               not null,
    Processed     bit
        constraint DF_settlement_ids_Status default 0               not null,
    CreationDate  datetime
        constraint DF_settlement_ids_CreationDate default getdate() not null,
    ProcessedDate datetime,
    SettlementId  uniqueidentifier                                  not null
)
go

create index IX_settlement_ids_processed_inclstmid
    on settlement_ids (Processed) include (SettlementId)
    with (fillfactor = 90)
go

create table sysdiagrams
(
    name         sysname not null,
    principal_id int     not null,
    diagram_id   int identity
        primary key,
    version      int,
    definition   varbinary(max),
    constraint UK_principal_name
        unique (principal_id, name)
)
go

exec sp_addextendedproperty 'microsoft_database_tools_support', 1, 'SCHEMA', 'dbo', 'TABLE', 'sysdiagrams'
go

create table systranschemas
(
    tabid    int            not null,
    startlsn binary(10)     not null,
    endlsn   binary(10)     not null,
    typeid   int default 52 not null
)
go

create unique clustered index uncsystranschemas
    on systranschemas (startlsn)
    with (fillfactor = 90)
go

create table tbl_ABE_Exepense_Doc_Log
(
    ID                int identity
        constraint PK_tbl_ABE_Exepense_Doc_Log
            primary key,
    UID               int                                                     not null,
    CLIENTID          int                                                     not null,
    AUTOAPPROVE       int
        constraint DF_tbl_ABE_Exepense_Doc_Log_AUTOAPPROVE default 0          not null,
    MASTERDEDUCTIONID int                                                     not null,
    CLIENTDEDUCTIONID int                                                     not null,
    ICDEDUCTIONID     int                                                     not null,
    ICID              int
        constraint DF_tbl_ABE_Exepense_Doc_Log_ICID default 0                 not null,
    DOCID             int
        constraint DF_tbl_ABE_Exepense_Doc_Log_DOCID default 0                not null,
    ISREMOVAL         int
        constraint DF_tbl_ABE_Exepense_Doc_Log_ISREMOVAL default 0            not null,
    CREATIONDATE      datetime
        constraint DF_tbl_ABE_Exepense_Doc_Log_CREATIONDATE default getdate() not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ABE_Exepense_Doc_Log',
     'COLUMN', 'AUTOAPPROVE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ABE_Exepense_Doc_Log',
     'COLUMN', 'ISREMOVAL'
go

create index IX_tbl_ABE_Exepense_Doc_Log_ICDEDUCTIONID
    on tbl_ABE_Exepense_Doc_Log (ICDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_ABE_Exepense_Doc_Log_clidedid_incl_icdedid
    on tbl_ABE_Exepense_Doc_Log (CLIENTDEDUCTIONID) include (ICDEDUCTIONID)
    with (fillfactor = 90)
go

create table tbl_ACHIT
(
    ID                int identity
        constraint PK_tbl_ACHIT
            primary key,
    CLIENTID          int
        constraint DF_tbl_ACHIT_CLIENTID default 0             not null,
    MASTERDEDUCTIONID int
        constraint DF_tbl_ACHIT_MASTERDEDUCTIONID default 0    not null,
    SENT              int
        constraint DF_tbl_ACHIT_SENT default 0                 not null,
    CREATIONDATE      datetime
        constraint DF_tbl_ACHIT_CREATIONDATE default getdate() not null,
    CHECKDATE         datetime                                 not null,
    SENTDATE          datetime,
    AMT               money                                    not null,
    ACCTNUM           varchar(100),
    ROUTINGNUM        varchar(100)
)
go

create table tbl_AutoTermLog
(
    ID           int identity
        constraint PK_tbl_AutoTermLog
            primary key,
    TYPE         int
        constraint DF_tbl_AutoTermLog_TYPE default 0                 not null,
    TRANID       int                                                 not null,
    CREATIONDATE datetime
        constraint DF_tbl_AutoTermLog_CREATIONDATE default getdate() not null,
    DESCRIPTION  varchar(200)                                        not null
)
go

create table tbl_BANKS
(
    ID                          int identity
        constraint PK_tbl_Banks
            primary key
                with (fillfactor = 80),
    COMPANYID                   int
        constraint DF_tbl_BANKS_COMPANYID default 0                                        not null,
    ACTIVE                      int
        constraint DF_tbl_BANKS_ACTIVE_1 default 1                                         not null,
    CheckSeq                    int                                                        not null,
    CREATIONDATE                datetime
        constraint DF_tbl_BANKS_CREATIONDATE default getdate()                             not null,
    CheckFree                   varchar(50)                                                not null,
    Short                       varchar(50)                                                not null,
    BankNumber                  varchar(50),
    BankName                    varchar(50)                                                not null,
    Address1                    varchar(50)                                                not null,
    Address2                    varchar(50),
    City                        varchar(50)                                                not null,
    State                       varchar(50)                                                not null,
    Zip                         varchar(50)                                                not null,
    AccountNum                  varchar(50)                                                not null,
    RoutingNum                  varchar(50)                                                not null,
    Contact                     varchar(50)                                                not null,
    Phone                       varchar(50)                                                not null,
    Ext                         varchar(50),
    CompanyName                 varchar(50)
        constraint DF_tbl_BANKS_CompanyName default 'The IC Advantage'                     not null,
    CompanyAddress1             varchar(50)
        constraint DF_tbl_BANKS_CompanyAddress1 default '2A Halfmoon Executive Park Drive' not null,
    CompanyAddress2             varchar(50),
    CompanyCity                 varchar(50)
        constraint DF_tbl_BANKS_CompanyCity default 'Clifton Park'                         not null,
    CompanyState                varchar(50)
        constraint DF_tbl_BANKS_CompanyState default 'NY'                                  not null,
    CompanyZip                  varchar(50)
        constraint DF_tbl_BANKS_CompanyZip default '12065'                                 not null,
    nacha_immediate_destination varchar(10),
    nacha_immediate_origin      varchar(10),
    nacha_destination           varchar(23),
    nacha_company_name_23       varchar(23),
    nacha_company_name_16       varchar(23)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_BANKS', 'COLUMN', 'ACTIVE'
go

create table tbl_BUSTYPE
(
    ID      int identity
        constraint PK_tbl_BUSTYPE
            primary key
                with (fillfactor = 90),
    BUSTYPE varchar(50) not null
)
go

create table tbl_BalanceTransfers
(
    ID                     int identity
        constraint PK_tbl_BalanceTransfers
            primary key,
    UID                    int                                             not null,
    CLIENTID               int                                             not null,
    From_MasterDeductionID int                                             not null,
    To_MasterDeductionID   int                                             not null,
    From_ICID              int                                             not null,
    To_ICID                int                                             not null,
    From_CCNum             varchar(50)                                     not null,
    To_CCNum               varchar(50)                                     not null,
    CreationDate           datetime
        constraint DF_tbl_BALANCE_TRANSFERS_CREATIONDATE default getdate() not null,
    Amount                 money                                           not null,
    Notes                  varchar(8000)
)
go

create table tbl_BankRouting
(
    ID                     int identity
        constraint PK_tbl_BankRouting_1
            primary key,
    RoutingNumber          nvarchar(9)   not null,
    AlternateRoutingNumber nvarchar(9)   not null,
    Type                   nchar(12)     not null,
    BankName               nvarchar(255),
    Address                nvarchar(255) not null,
    CountryCode            nvarchar(2),
    CreationDate           datetime
        constraint DF_tbl_BankRouting_CreationDate default getdate()
)
go

create table tbl_BlueEliteQueue
(
    ID           int identity
        constraint PK_tbl_BlueEliteQueue
            primary key,
    REFID        int                                                    not null,
    SENT         int
        constraint DF_tbl_BlueEliteQueue_SENT default 0                 not null,
    SENDNOW      int                                                    not null,
    CLIENTID     int                                                    not null,
    NOTIFY       int
        constraint DF_tbl_BlueEliteQueue_NOTIFY default 0               not null,
    CREATIONDATE datetime
        constraint DF_tbl_BlueEliteQueue_CREATIONDATE default getdate() not null,
    SENTDATE     datetime,
    CHECKDATE    datetime                                               not null,
    BATCHLETTER  varchar(50)                                            not null,
    BE_CUSTID    varchar(50)                                            not null,
    BE_CARDID    varchar(50)                                            not null,
    NAMEorSUB    varchar(100)                                           not null,
    AMT          money                                                  not null,
    XMLREQUEST   varchar(500),
    XMLRESPONSE  varchar(500)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_BlueEliteQueue', 'COLUMN',
     'SENT'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_BlueEliteQueue', 'COLUMN',
     'SENDNOW'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes For Amounts Over $5000', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_BlueEliteQueue', 'COLUMN', 'NOTIFY'
go

create index IX_tbl_BlueEliteQueue_notify_amt_incl_becustid
    on tbl_BlueEliteQueue (NOTIFY, AMT) include (BE_CUSTID)
    with (fillfactor = 90)
go

create index IX_tbl_BlueEliteQueue_sent_notify_amt_incl1
    on tbl_BlueEliteQueue (SENT, NOTIFY, AMT) include (ID, BE_CUSTID, BE_CARDID, NAMEorSUB)
    with (fillfactor = 90)
go

create index IX_tbl_BlueEliteQueue_sent_chkdt_amt_incl1
    on tbl_BlueEliteQueue (SENT, CHECKDATE, AMT) include (ID, BE_CUSTID, BE_CARDID, NAMEorSUB)
    with (fillfactor = 90)
go

create index IX_tbl_BlueEliteQueue_btchltr_crdate_incl1
    on tbl_BlueEliteQueue (BATCHLETTER, CREATIONDATE) include (REFID, SENDNOW, CLIENTID, BE_CUSTID, BE_CARDID, NAMEorSUB, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_BlueEliteQueue_refid_snt_sndnw_amt_incl_1
    on tbl_BlueEliteQueue (REFID, SENT, SENDNOW, AMT) include (ID, BE_CUSTID, BE_CARDID, NAMEorSUB)
    with (fillfactor = 90)
go

create table tbl_BlueEliteSendNow
(
    SEND_NOW int not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Off, 1=On', 'SCHEMA', 'dbo', 'TABLE', 'tbl_BlueEliteSendNow', 'COLUMN',
     'SEND_NOW'
go

create table tbl_BusinessSetup
(
    ID           int identity
        constraint PK_tbl_BusinessSetup
            primary key,
    CLIENTID     int                                                   not null,
    STATUS       int
        constraint DF_tbl_BusinessSetup_STATUS default 0               not null,
    INBUSINESS   int                                                   not null,
    CREATIONDATE datetime
        constraint DF_tbl_BusinessSetup_CREATIONDATE default getdate() not null,
    BUSTYPE      varchar(50)                                           not null,
    SSN          varchar(100)                                          not null,
    FNAME        varchar(100)                                          not null,
    MNAME        varchar(100),
    LNAME        varchar(100)                                          not null,
    ADDRESS1     varchar(100)                                          not null,
    ADDRESS2     varchar(100),
    CITY         varchar(100)                                          not null,
    STATE        varchar(50)                                           not null,
    ZIP          varchar(50)                                           not null,
    COUNTY       varchar(100),
    BUSINESS1    varchar(100)                                          not null,
    BUSINESS2    varchar(100),
    BUSINESS3    varchar(100)
)
go

exec sp_addextendedproperty 'MS_Description', '0=New', 'SCHEMA', 'dbo', 'TABLE', 'tbl_BusinessSetup', 'COLUMN', 'STATUS'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_BusinessSetup', 'COLUMN',
     'INBUSINESS'
go

create table tbl_CALLPURPOSE
(
    ID           int identity
        constraint PK_tbl_CallPurpose
            primary key,
    CLIENTID     int                                                 not null,
    CREATIONDATE datetime
        constraint DF_tbl_CallPurpose_CREATIONDATE default getdate() not null,
    CALL_PURPOSE varchar(50)                                         not null
)
go

create table tbl_CALLS
(
    ID                     int identity
        constraint PK_tbl_Calls
            primary key,
    CPID                   int                                 not null
        constraint FK_tbl_CALLS_tbl_CALLPURPOSE
            references tbl_CALLPURPOSE,
    CALLED                 int
        constraint DF_tbl_CALLS_CALLED default (-1)            not null,
    EID                    int
        constraint DF_tbl_CALLS_EID default 0                  not null,
    ICID                   int
        constraint DF_tbl_CALLS_ICID default 0                 not null,
    CALLID                 int
        constraint DF_tbl_CALLS_CALLID default 0               not null,
    RESULT                 int
        constraint DF_tbl_Calls_RESULT default (-1)            not null,
    ATTEMPTS               int
        constraint DF_tbl_Calls_ATTEMPTS default 0             not null,
    DURATION               int
        constraint DF_tbl_Calls_DURATION default 0             not null,
    CALLEE_TYPE            int
        constraint DF_tbl_Calls_CALLEE_TYPE default (-1)       not null,
    CREATIONDATE           datetime
        constraint DF_tbl_Calls_CREATIONDATE default getdate() not null,
    LAST_ATTEMPT_TIMESTAMP datetime,
    PHONE_NUMBER           varchar(50)                         not null
)
go

exec sp_addextendedproperty 'MS_Description', '1=Transcard', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CALLS', 'COLUMN', 'CPID'
go

exec sp_addextendedproperty 'MS_Description', '-1=New, 0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CALLS', 'COLUMN',
     'CALLED'
go

exec sp_addextendedproperty 'MS_Description', '0=Failed, 1=Complete', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CALLS', 'COLUMN',
     'RESULT'
go

exec sp_addextendedproperty 'MS_Description', '0=voice, 1=answeringmachine, 2=fax, 3=busy, 4=noanswer, 5=operator',
     'SCHEMA', 'dbo', 'TABLE', 'tbl_CALLS', 'COLUMN', 'CALLEE_TYPE'
go

create table tbl_CALLS_temp
(
    ID           int identity
        constraint PK_tbl_CALLS_temp
            primary key,
    ICID         int         not null,
    PHONE_NUMBER varchar(50) not null
)
go

create table tbl_CATEGORIES
(
    ID                    int identity
        constraint PK_tbl_Categories
            primary key
                with (fillfactor = 90),
    ISAUTOAUTH            int
        constraint DF_tbl_CATEGORIES_ISAUTOAUTH default 0            not null,
    ISRELEASE             int
        constraint DF_tbl_CATEGORIES_ISRELEASE default 0             not null,
    AUTORECALCULATE       int
        constraint DF_tbl_CATEGORIES_AUTORECALCULATE default 0       not null,
    CATEGORY              varchar(50)                                not null,
    IS_IC_INSURE_CATEGORY bit
        constraint DF_tbl_CATEGORIES_IS_IC_INSURE_CATEGORY default 0 not null
)
go

exec sp_addextendedproperty 'MS_Description',
     'If true, this category is meant to be used by IC Insure only. These categories are not to be deleted by any UI',
     'SCHEMA', 'dbo', 'TABLE', 'tbl_CATEGORIES', 'COLUMN', 'IS_IC_INSURE_CATEGORY'
go

create table tbl_CHECKS
(
    ID                     int identity (21369, 1)
        constraint PK_tbl_CHECKS
            primary key
                with (fillfactor = 90),
    TYPE                   int                                 not null,
    PAYPERIOD              int                                 not null,
    INVOICEID              int                                 not null,
    CHECK_DATE             datetime                            not null,
    CHCK                   int                                 not null,
    AMT                    money                               not null,
    CREATIONDATE           datetime
        constraint DF_tbl_CHECKS_timestamp_1 default getdate() not null,
    BANKID                 int                                 not null,
    CLIENTID               int                                 not null,
    acctid                 int                                 not null,
    ICID                   int                                 not null,
    ROLLUPID               int                                 not null,
    id3rdParty             int,
    memo                   varchar(50),
    VOID                   int
        constraint DF_tbl_CHECKS_VOID default 0                not null,
    RECONCILE              int
        constraint DF_tbl_CHECKS_RECONCILE default 0           not null,
    RECONCILEDATE          datetime,
    RECONCILESTATEMENTDATE datetime,
    RECONCILEUSER          int
        constraint DF_tbl_CHECKS_RECONCILEUSER default 0       not null,
    ManifestId             int default 0                       not null,
    HeldFund               int
        constraint DF_tbl_Checks_HeldFund default 0            not null,
    HeldFundDate           datetime,
    ReleaseFund            int
        constraint DF_tbl_Checks_ReleaseFund default 0         not null,
    ReleaseFundDate        datetime,
    settlement_id          uniqueidentifier,
    icm_settlement_id      uniqueidentifier
)
go

create index IX_CHECKS_ManifestId
    on tbl_CHECKS (ManifestId)
go

create index IX_tbl_CHECKS_rollupid
    on tbl_CHECKS (ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_invid_chk_void_incl_amt
    on tbl_CHECKS (INVOICEID, CHCK, VOID) include (AMT)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_cliid
    on tbl_CHECKS (CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_chk_cliid
    on tbl_CHECKS (CHCK, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_chk_icid_rlupid_vd_crdt_incl1
    on tbl_CHECKS (CHCK, ICID, ROLLUPID, VOID, CREATIONDATE) include (ID, CHECK_DATE, AMT, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_icid_id
    on tbl_CHECKS (ICID, ID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_type_accitid_incl_id
    on tbl_CHECKS (TYPE, acctid) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_chck_void_incl1
    on tbl_CHECKS (CHCK, VOID) include (INVOICEID, CHECK_DATE, AMT, CLIENTID, ICID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_cliid_incl_id_chk_actid
    on tbl_CHECKS (CLIENTID) include (ID, CHCK, acctid)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_cliid_icid_incl_ic_chck
    on tbl_CHECKS (CLIENTID, ICID) include (ID, CHCK)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_cliid_acctid_incl_invid_id_chk
    on tbl_CHECKS (CLIENTID, acctid) include (INVOICEID, ID, CHCK)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_chck_void_hldfnd_incl1
    on tbl_CHECKS (CHCK, VOID, HeldFund) include (ID, CLIENTID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_chck_void_hldfnd_incl2
    on tbl_CHECKS (CHCK, VOID, HeldFund) include (ID, CLIENTID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_cliid_rlupid_incl_id_chk
    on tbl_CHECKS (CLIENTID, ROLLUPID) include (ID, CHCK)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_chck_void_incl2
    on tbl_CHECKS (CHCK, VOID) include (INVOICEID, CHECK_DATE, AMT, CLIENTID, ROLLUPID, HeldFund)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_cliid_cover1
    on tbl_CHECKS (CLIENTID) include (ID, TYPE, PAYPERIOD, INVOICEID, CHECK_DATE, CHCK, AMT, CREATIONDATE, BANKID,
                                      acctid, ICID, ROLLUPID, id3rdParty, memo, VOID, RECONCILE, RECONCILEDATE,
                                      RECONCILESTATEMENTDATE, RECONCILEUSER, ManifestId, HeldFund, settlement_id,
                                      icm_settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_chkdt_cover1
    on tbl_CHECKS (CHECK_DATE) include (ID, INVOICEID, CHCK, AMT, CREATIONDATE, BANKID, CLIENTID, acctid, ICID,
                                        ROLLUPID, VOID, HeldFund, HeldFundDate, ReleaseFund, ReleaseFundDate)
    with (fillfactor = 90)
go

create table tbl_CHECKS_HISTORY
(
    ID                      int                                                not null
        constraint PK_tbl_CHECKS_HISTORY
            primary key
                with (fillfactor = 90),
    IMPORT                  int
        constraint DF_tbl_CHECKS_HISTORY_IMPORT default 0                      not null,
    QUE                     int
        constraint DF_tbl_CHECKS_HISTORY_QUE default 0                         not null,
    DD                      int
        constraint DF_tbl_CHECKS_HISTORY_DD default 0                          not null,
    PP                      int
        constraint DF_tbl_CHECKS_HISTORY_PP_1 default 0                        not null,
    PPVOID                  int
        constraint DF_tbl_CHECKS_HISTORY_PPVOID_1 default 0                    not null,
    RVOID                   int
        constraint DF_tbl_CHECKS_HISTORY_RVOID_1 default 0                     not null,
    RNUM                    int
        constraint DF_tbl_CHECKS_HISTORY_RNUM_1 default 0                      not null,
    RCLIENT                 int
        constraint DF_tbl_CHECKS_HISTORY_RCLIENT_1 default 0                   not null,
    TYPE                    int                                                not null,
    PAYPERIOD               int                                                not null,
    INVOICEID               int                                                not null,
    CHECK_DATE              datetime                                           not null,
    VOID_DATE               datetime,
    CHCK                    int                                                not null,
    AMT                     money                                              not null,
    CREATIONDATE            datetime                                           not null,
    BANKID                  int                                                not null,
    CLIENTID                int                                                not null,
    acctid                  int                                                not null,
    ICID                    int                                                not null,
    ROLLUPID                int                                                not null,
    id3rdParty              int,
    memo                    varchar(50),
    VOID                    int                                                not null,
    SUSPEND                 int
        constraint DF_tbl_CHECKS_HISTORY_SUSPEND default 0                     not null,
    RECONCILE               int
        constraint DF_tbl_CHECKS_HISTORY_RECONCILE default 0                   not null,
    RECONCILEDATE           datetime,
    RECONCILESTATEMENTDATE  datetime,
    RECONCILEUSER           int
        constraint DF_tbl_CHECKS_HISTORY_RECONCILEUSER default 0               not null,
    ManifestId              int default 0                                      not null,
    HeldFund                int
        constraint DF_tbl_Checks_History_HeldFund default 0                    not null,
    HeldFundDate            datetime,
    ReleaseFund             int
        constraint DF_tbl_Checks_History_ReleaseFund default 0                 not null,
    ReleaseFundDate         datetime,
    settlement_id           uniqueidentifier,
    icm_settlement_id       uniqueidentifier,
    notified                bit
        constraint DF_tbl_checks_history_notified default 0                    not null,
    auto_master_sent        int
        constraint df_tbl_checks_history_auto_master_sent default 0            not null,
    queued_for_notification bit default 0                                      not null,
    partnerDisbursementId   uniqueidentifier
        constraint df_tbl_checks_history_partnerDisbursementId default newid() not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CHECKS_HISTORY', 'COLUMN',
     'IMPORT'
go

exec sp_addextendedproperty 'MS_Description', 'Report Void Regsiter', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CHECKS_HISTORY',
     'COLUMN', 'RVOID'
go

exec sp_addextendedproperty 'MS_Description', 'Report Number Regsiter', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CHECKS_HISTORY',
     'COLUMN', 'RNUM'
go

exec sp_addextendedproperty 'MS_Description', 'Report Client Regsiter', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CHECKS_HISTORY',
     'COLUMN', 'RCLIENT'
go

create index IX_Index
    on tbl_CHECKS_HISTORY (ID, ICID, ROLLUPID, CLIENTID, VOID, CHECK_DATE)
go

create index IX_tbl_CHECKS_HISTORY_ICID
    on tbl_CHECKS_HISTORY (ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_dd_invid_chck_incl_amt
    on tbl_CHECKS_HISTORY (DD, INVOICEID, CHCK) include (AMT)
    with (fillfactor = 90)
go

create index _dta_index_tbl_CHECKS_HISTORY_10_1718099565__K19_K25_K17_K1_K22_13
    on tbl_CHECKS_HISTORY (CLIENTID, VOID, CREATIONDATE, ID, ROLLUPID) include (CHECK_DATE)
go

create index tbl_CHECKS_HISTORY_INVOICEID
    on tbl_CHECKS_HISTORY (INVOICEID)
go

create index IX_tbl_CHECKS_HISTORY_ROLLUPID
    on tbl_CHECKS_HISTORY (ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_que_acctid_void_chkdt_chck_incl_1
    on tbl_CHECKS_HISTORY (QUE, CLIENTID, acctid, VOID, CHECK_DATE, CHCK) include (ID, ICID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_dd_chk_acctid_void_chkdt_incl1
    on tbl_CHECKS_HISTORY (DD, CHCK, acctid, VOID, CHECK_DATE) include (ID, IMPORT, PP, PPVOID, INVOICEID, VOID_DATE,
                                                                        AMT, CREATIONDATE, BANKID, CLIENTID, ICID,
                                                                        ROLLUPID, HeldFund, HeldFundDate, ReleaseFund,
                                                                        ReleaseFundDate)
    with (fillfactor = 90)
go

create index tbl_CHECKS_HISTORY_dd_chk_icid_void_crdt_incl1
    on tbl_CHECKS_HISTORY (DD, CHCK, ICID, VOID, CREATIONDATE) include (ID, CHECK_DATE, AMT, CLIENTID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_dd_chk_cliid_acctid_void_chkdt_incl1
    on tbl_CHECKS_HISTORY (DD, CHCK, CLIENTID, acctid, VOID, CHECK_DATE) include (ID, IMPORT, PP, PPVOID, INVOICEID,
                                                                                  VOID_DATE, AMT, CREATIONDATE, BANKID,
                                                                                  ICID, ROLLUPID, HeldFund,
                                                                                  HeldFundDate, ReleaseFund,
                                                                                  ReleaseFundDate)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_cliid_void_chkdt_incl1
    on tbl_CHECKS_HISTORY (CLIENTID, VOID, CHECK_DATE) include (ID, TYPE, CHCK, AMT, ICID, ROLLUPID, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_chk_void_incl_amt
    on tbl_CHECKS_HISTORY (INVOICEID, CHCK, VOID) include (AMT)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_incl_chkdt
    on tbl_CHECKS_HISTORY (INVOICEID) include (CHECK_DATE)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_pp_ppvd_bnkid_actid_rlpid_chk_crdt_incl1
    on tbl_CHECKS_HISTORY (PP, PPVOID, BANKID, acctid, ROLLUPID, CHCK, CREATIONDATE) include (ID, INVOICEID, CHECK_DATE, AMT, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_bnkid_rllupid_incl1
    on tbl_CHECKS_HISTORY (BANKID, ROLLUPID) include (ID, DD, TYPE, PAYPERIOD, INVOICEID, CHECK_DATE, CHCK, AMT, VOID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_cliid_incl1
    on tbl_CHECKS_HISTORY (INVOICEID, CLIENTID) include (CHECK_DATE, CHCK, AMT, BANKID, ICID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_cliid_acctid_icid_crdt_incl_chkt_rlupid
    on tbl_CHECKS_HISTORY (CLIENTID, acctid, ICID, CREATIONDATE) include (CHECK_DATE, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_impt_invid_chk_incl1
    on tbl_CHECKS_HISTORY (IMPORT, INVOICEID, CHCK) include (ID, DD, CHECK_DATE, AMT, BANKID, ROLLUPID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_void_acctid_incl1
    on tbl_CHECKS_HISTORY (INVOICEID, VOID, acctid) include (CHCK, ID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_rllupid_incl_id
    on tbl_CHECKS_HISTORY (INVOICEID, ROLLUPID) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_chk_bnkid_id_acctid_incl_chkdt
    on tbl_CHECKS_HISTORY (CHCK, BANKID, ID, acctid) include (CHECK_DATE)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_incl1
    on tbl_CHECKS_HISTORY (INVOICEID) include (ID, DD, CHECK_DATE, CHCK, AMT, BANKID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_incl2
    on tbl_CHECKS_HISTORY (INVOICEID) include (ID, DD, CHECK_DATE, CHCK, AMT, BANKID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_cover1
    on tbl_CHECKS_HISTORY (INVOICEID) include (ID, IMPORT, DD, PP, PPVOID, CHECK_DATE, VOID_DATE, CHCK, AMT,
                                               CREATIONDATE, BANKID, CLIENTID, acctid, ICID, ROLLUPID, VOID, HeldFund,
                                               HeldFundDate, ReleaseFund, ReleaseFundDate)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_impt_chck_incl1
    on tbl_CHECKS_HISTORY (IMPORT, CHCK) include (ID, INVOICEID, CHECK_DATE, AMT, BANKID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_impt_chck_incl2
    on tbl_CHECKS_HISTORY (IMPORT, CHCK) include (ID, INVOICEID, CHECK_DATE, AMT, BANKID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_rlpid_chkdt_amt_cover1
    on tbl_CHECKS_HISTORY (ROLLUPID, CHECK_DATE, AMT) include (ID, CLIENTID, ICID, VOID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_rlpid_void_chkdt_incl1
    on tbl_CHECKS_HISTORY (ROLLUPID, VOID, CHECK_DATE) include (ID, INVOICEID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_icid_void_chkdt_incl_1
    on tbl_CHECKS_HISTORY (ICID, VOID, CHECK_DATE) include (ID, TYPE, CHCK, AMT, CLIENTID, ROLLUPID, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_rlpid_void_voiddt_amt_incl_1
    on tbl_CHECKS_HISTORY (ROLLUPID, VOID, VOID_DATE, AMT) include (ID, CHECK_DATE, CLIENTID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_rlpid_void_chkdt_amt_incl_1
    on tbl_CHECKS_HISTORY (ROLLUPID, VOID, CHECK_DATE, AMT) include (ID, VOID_DATE, CLIENTID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_chkdt_cliid_cover_1
    on tbl_CHECKS_HISTORY (CHECK_DATE, CLIENTID) include (ID, IMPORT, DD, PP, PPVOID, INVOICEID, VOID_DATE, CHCK, AMT,
                                                          CREATIONDATE, BANKID, acctid, ICID, ROLLUPID, VOID, HeldFund,
                                                          HeldFundDate, ReleaseFund, ReleaseFundDate)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_invid_dd
    on tbl_CHECKS_HISTORY (INVOICEID, DD)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_void_chkdt_incl_1
    on tbl_CHECKS_HISTORY (VOID, CHECK_DATE) include (ID, CLIENTID, ICID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_icid_void_voiddt_incl1
    on tbl_CHECKS_HISTORY (ICID, VOID, VOID_DATE) include (ID, CHECK_DATE, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_CHECKS_HISTORY_ppvd_bnkid_chk_crdt_incl_pp_invid_vd
    on tbl_CHECKS_HISTORY (PPVOID, BANKID, CHCK, CREATIONDATE) include (PP, INVOICEID, VOID)
    with (fillfactor = 90)
go

create table tbl_CHECK_ITEMS
(
    ID            int identity (72017, 1)
        constraint PK_tbl_CHECK_ITEMS
            primary key
                with (fillfactor = 90),
    IDID          int          not null
        constraint FK_tbl_CHECK_ITEMS_tbl_CHECKS
            references tbl_CHECKS
            on update cascade on delete cascade,
    CHECKID       int          not null,
    HEADER        varchar(50)  not null,
    DESCR         varchar(100) not null,
    AMT           money        not null,
    invoiceid     int,
    transactionid int
)
go

create index IX_tbl_CHECK_ITEMS_idid
    on tbl_CHECK_ITEMS (IDID)
    with (fillfactor = 90)
go

create table tbl_CHECK_ITEM_HISTORY
(
    ID            int          not null
        constraint PK_tbl_CHECK_ITEM_HISTORY
            primary key
                with (fillfactor = 90),
    IDID          int          not null
        constraint FK_tbl_CHECK_ITEM_HISTORY_tbl_CHECKS_HISTORY
            references tbl_CHECKS_HISTORY
            on update cascade on delete cascade,
    CHECKID       int          not null,
    HEADER        varchar(50)  not null,
    DESCR         varchar(100) not null,
    AMT           money        not null,
    invoiceid     int,
    transactionid int
)
go

create index IDX_IDID
    on tbl_CHECK_ITEM_HISTORY (IDID, CHECKID)
go

create index _dta_index_tbl_CHECK_ITEM_HISTORY_10_1362819917__K2_K1_5_6
    on tbl_CHECK_ITEM_HISTORY (IDID, ID) include (DESCR, AMT)
go

create index IX_tbl_CHECK_ITEM_HISTORY_idid_incl1
    on tbl_CHECK_ITEM_HISTORY (IDID) include (ID, CHECKID, HEADER, DESCR, AMT)
    with (fillfactor = 90)
go

create table tbl_CHECK_ITEM_HISTORY_temp_Legacy
(
    ID      int          not null,
    IDID    int          not null,
    CHECKID int          not null,
    HEADER  varchar(50)  not null,
    DESCR   varchar(100) not null,
    AMT     money        not null
)
go

create index IDX_IDID
    on tbl_CHECK_ITEM_HISTORY_temp_Legacy (IDID)
go

create table tbl_CH_EffectiveDates
(
    ID            int identity
        constraint PK_tbl_CH_EffectiveDates
            primary key,
    CHECKID       int                                                      not null
        constraint FK_tbl_CH_EffectiveDates_tbl_CHECKS_HISTORY
            references tbl_CHECKS_HISTORY,
    CREATIONDATE  datetime
        constraint DF_tbl_CH_EffectiveDates_CREATIONDATE default getdate() not null,
    EFFECTIVEDATE datetime                                                 not null
)
go

create table tbl_CLIENTGROUPS
(
    ID           int identity
        constraint PK_tbl_CLIENTGROUPS
            primary key,
    ACTIVE       int
        constraint DF_tbl_CLIENTGROUPS_ACTIVE_1 default 1             not null,
    CREATIONDATE datetime
        constraint DF_tbl_CLIENTGROUPS_CREATIONDATE default getdate() not null,
    CLIENTGROUP  varchar(50)                                          not null,
    NETSUITEID   bigint
)
go

grant select on tbl_CLIENTGROUPS to receivablesmgr_uat
go

create table tbl_CLIENTNOTES
(
    ID           int identity
        constraint PK_tbl_ClientNotes
            primary key,
    UID          int                                                 not null,
    CLIENTID     int                                                 not null,
    CREATIONDATE datetime
        constraint DF_tbl_ClientNotes_CREATIONDATE default getdate() not null,
    NOTES        varchar(8000)                                       not null
)
go

create table tbl_CLIENTS
(
    ID                             int identity
        constraint PK_tbl_CLIENTS
            primary key
                with (fillfactor = 80),
    UID                            int                                                                                                        not null,
    EQ                             int
        constraint DF_tbl_CLIENTS_EQ default 0                                                                                                not null,
    INTEGRITY                      int
        constraint DF_tbl_CLIENTS_INTEGRITY default 0                                                                                         not null,
    TCC                            int
        constraint DF_tbl_CLIENTS_TCC default 0                                                                                               not null,
    PAYMENTOPTIONS                 int
        constraint DF_tbl_CLIENTS_PAYMENTOPTIONS default 0                                                                                    not null,
    CHECKQUE                       int
        constraint DF_tbl_CLIENTS_CHECKQUE default 2                                                                                          not null,
    ONLYCHECKS                     int
        constraint DF_tbl_CLIENTS_ONLYCHECKS default 0                                                                                        not null,
    ALLOWNEG                       int
        constraint DF_tbl_CLIENTS_ALLOWNEG default 0                                                                                          not null,
    ALLOWENROLLMENT                int
        constraint DF_tbl_CLIENTS_ALLOWENROLLMENT default 0                                                                                   not null,
    ALLOWESIGN                     int
        constraint DF_tbl_CLIENTS_ALLOWESIGN_1 default 0                                                                                      not null,
    ALLOWBKCHECK                   int
        constraint DF_tbl_CLIENTS_ALLOWBKCHECK_1 default 0                                                                                    not null,
    ALLOWLOAN                      int
        constraint DF_tbl_CLIENTS_ALLOWLOAN_1 default 0                                                                                       not null,
    AllowNewHire                   int
        constraint DF_tbl_CLIENTS_AllowNewHire default 1                                                                                      not null,
    AutoApprove                    int
        constraint DF_tbl_CLIENTS_AutoApprove default 0                                                                                       not null,
    PROCESSOR                      int                                                                                                        not null,
    MANAGER                        int                                                                                                        not null,
    SALES                          int
        constraint DF_tbl_CLIENTS_SALES_1 default 0                                                                                           not null,
    ACTIVE                         int
        constraint DF_tbl_CLIENTS_ACTIVE default 1                                                                                            not null,
    ASSIGNCOMMISSION               int
        constraint DF_tbl_CLIENTS_ASSIGNCOMMISSION default 0                                                                                  not null,
    AutoOrderCard                  int
        constraint DF_tbl_CLIENTS_AutoOrderCard default 0                                                                                     not null,
    ABE                            int
        constraint DF_tbl_CLIENTS_ABE default 0                                                                                               not null,
    ACHDEBIT                       int
        constraint DF_tbl_CLIENTS_ACHDEBIT default 0                                                                                          not null,
    TenNinetyNine                  int
        constraint DF_tbl_CLIENTS_TenNinetyNine default 1                                                                                     not null,
    PercentBGCK                    money
        constraint DF_tbl_CLIENTS_PercentBGCK_1 default (-1)                                                                                  not null,
    PercentOCCACC                  money
        constraint DF_tbl_CLIENTS_PERCENTAGE default 0                                                                                        not null,
    PercentCHECKS                  money
        constraint DF_tbl_CLIENTS_PercentCHECKS default 0                                                                                     not null,
    PercentSETUP                   money
        constraint DF_tbl_CLIENTS_PercentSETUP default 0                                                                                      not null,
    PREFERENCES                    int
        constraint DF_tbl_CLIENTS_PREFERENCES default 0                                                                                       not null,
    FREQUENCY                      int
        constraint DF_tbl_CLIENTS_FREQUENCY default 0                                                                                         not null,
    COMPANYID                      int                                                                                                        not null,
    CHECKSTYLE                     int                                                                                                        not null,
    IMPORT                         int                                                                                                        not null,
    SORT                           int
        constraint DF_tbl_CLIENTS_SORT default 0                                                                                              not null,
    CLOSED                         int
        constraint DF_tbl_CLIENTS_CLOSED default 0                                                                                            not null,
    BANKID                         int                                                                                                        not null,
    BANKID2                        int                                                                                                        not null,
    FEESCHEDULE                    int,
    IDBusType                      int                                                                                                        not null,
    IDPayInterval                  int                                                                                                        not null,
    IDSettlements                  int,
    PAYDAY1                        int,
    PAYDAY2                        int,
    DDTYPE                         int
        constraint DF_tbl_CLIENTS_DDTYPE_1 default 0                                                                                          not null,
    CHARGEICSETUPCHARGE            int
        constraint DF_tbl_CLIENTS_CHARGEICSETUPCHARGE_1 default 0                                                                             not null,
    CHARGECHECKCHARGE              int
        constraint DF_tbl_CLIENTS_CHARGECHECKCHARGE_1 default 0                                                                               not null,
    MEDICAL                        int                                                                                                        not null,
    ISCLIENTPOR                    int
        constraint DF_tbl_CLIENTS_ISCLIENTPOR default 0                                                                                       not null,
    SIGNATURE_REQ                  int
        constraint DF_tbl_CLIENTS_SIGNATURE_REQ default 0                                                                                     not null,
    CREATIONDATE                   datetime
        constraint DF_tbl_CLIENTS_CREATIONDATE default getdate()                                                                              not null,
    DATEFIRSTPAYMENT               datetime                                                                                                   not null,
    DATELASTPAYMENT                datetime,
    FTOCCACCRATE                   money                                                                                                      not null,
    PTOCCACCRATE1                  money                                                                                                      not null,
    PTOCCACCRATE2                  money                                                                                                      not null,
    PTOCCACCRATE                   money                                                                                                      not null,
    ICSETUPCHARGE                  money,
    CHECKCHARGE                    money,
    ACCTNUM                        varchar(50),
    ROUTINGNUM                     varchar(50),
    NAME                           varchar(50)                                                                                                not null,
    ADDR1                          varchar(50)                                                                                                not null,
    ADDR2                          varchar(50),
    CITY                           varchar(50)                                                                                                not null,
    STATE                          varchar(50)                                                                                                not null,
    BASEDSTATE                     varchar(50)                                                                                                not null,
    ZIP                            varchar(50)                                                                                                not null,
    phWORK                         varchar(50),
    phWORKEXT                      varchar(50),
    phMOBILE                       varchar(50),
    phPAGER                        varchar(50),
    TAXID                          varchar(50),
    CONTACT                        varchar(100),
    NOTES                          varchar(1000),
    FAX                            varchar(50),
    EMAIL                          varchar(50),
    CONTACT2                       varchar(50),
    phWORK2                        varchar(50),
    phWORKEXT2                     varchar(50),
    phMOBILE2                      varchar(50),
    phPAGER2                       varchar(50),
    FAX2                           varchar(50),
    EMAIL2                         varchar(50),
    URL                            varchar(1000),
    CHECKAREA1                     varchar(1000),
    CHECKAREA2                     varchar(1000),
    CHECKAREA3                     varchar(1000),
    P_BOID                         int,
    P_PRIORITYID                   int,
    P_HIGHLIGHTED                  int
        constraint DF_tbl_CLIENTS_P_HIGHLIGHTED_1 default 0                                                                                   not null,
    P_SUBMIT                       int
        constraint DF_tbl_CLIENTS_P_SUBMIT_1 default 0                                                                                        not null,
    P_SENDEMAIL                    int
        constraint DF_tbl_CLIENTS_P_SENDEMAIL_1 default 0                                                                                     not null,
    P_EMAILDIST                    varchar(100),
    P_FOLDERID                     varchar(100),
    P_COMMENTS                     varchar(200),
    P_SUBJECTTYPE                  varchar(100),
    P_POSITION                     varchar(100),
    P_FROMDATE                     varchar(100),
    P_CUSTID                       varchar(100),
    P_USERNAME                     varchar(100),
    P_PASSWORD                     varchar(100),
    P_ADDSERVICES                  varchar(1000),
    P_ADDORDERS                    varchar(1000),
    ACHNAME                        varchar(100),
    PARENT_COMPANY                 varchar(100),
    INDUSTRY                       varchar(50),
    PROGRAM_TYPE                   varchar(50),
    IS_DEMO                        tinyint
        constraint DF_tbl_CLIENTS_IS_DEMO default 0                                                                                           not null,
    COUNTRY_CODE                   varchar(3)
        constraint DF_tbl_CLIENTS_COUNTRY_CODE default 'USA'                                                                                  not null,
    ALLOW_NEG_COMMISSION           int
        constraint DF_tbl_Clients_ALLOW_NEG_COMMISSION default 0                                                                              not null,
    NETSUITEID                     bigint,
    WIRE_TO_ACCOUNT_NUMBER         varchar(17)
        constraint DF_tbl_CLIENTS_WIRE_TO_ACCOUNT_NUMBER default CONVERT([varchar](17), NEXT VALUE FOR [Wells_Fargo_Account_Number_Sequence]) not null
        constraint IX_tbl_CLIENTS
            unique
                with (fillfactor = 80),
    AUTO_TERM_TYPE                 int
        constraint DF_tbl_CLIENTS_AUTO_TERM_TYPE default 1                                                                                    not null,
    AUTO_TERM_DAYS                 int
        constraint DF_tbl_CLIENTS_AUTO_TERM_DAYS default [dbo].[fnNewHireDefaultValue]()                                                      not null,
    require_business_profile       bit,
    org_id                         bigint                                                                                                     not null,
    P_SERVICEMODE                  varchar(50),
    program_id                     bigint,
    minimum_processing_fee         money
        constraint DF_tbl_CLIENTS_minimum_processing_fee default 5,
    show_clientspecificid_on_check int
        constraint DF_tbl_CLIENTS_show_clientspecificid_on_check default 0                                                                    not null,
    commission_format              varchar(20),
    order_blue_elite               int
        constraint DF_tbl_CLIENTS_ORDER_BLUE_ELITE default 1                                                                                  not null,
    dot_number                     varchar(20),
    client_guid                    uniqueidentifier
        constraint DF_tbl_CLIENTS_client_guid default newid()                                                                                 not null,
    allow_auto_master_sent         int
        constraint DF_tbl_CLIENTS_allow_auto_master_sent default 0                                                                            not null,
    cms_fee_name                   varchar(100)
        constraint DF_tbl_CLIENTS_cms_fee_name default 'CMS FEE'                                                                              not null,
    client_fee_remove_insurance_Y  money
        constraint DF_tbl_CLIENTS_client_fee_remove_insurance_Y default 0                                                                     not null,
    client_fee_remove_insurance_N  money
        constraint DF_tbl_CLIENTS_client_fee_remove_insurance_N default 0                                                                     not null,
    policy_file_path               varchar(200),
    card_file_path                 varchar(200),
    rip_ein                        int
        constraint DF_tbl_CLIENTS_rip_ein default 0                                                                                           not null,
    process_api_only               int
        constraint DF_tbl_CLIENTS_process_api_only default 0                                                                                  not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Off, 1=On-Single, 2=On-All', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS',
     'COLUMN', 'EQ'
go

exec sp_addextendedproperty 'MS_Description', '0=Off, 1=On', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'INTEGRITY'
go

exec sp_addextendedproperty 'MS_Description', '0=Off, 1=On', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN', 'TCC'
go

exec sp_addextendedproperty 'MS_Description', '0=Allow DD or TC, 1=No DD or TC, 2=Only TC', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS', 'COLUMN', 'PAYMENTOPTIONS'
go

exec sp_addextendedproperty 'MS_Description', '0=PrintAll, 1=Just Checks', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS',
     'COLUMN', 'ONLYCHECKS'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'ALLOWNEG'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'ALLOWENROLLMENT'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=NoCredit, 2=WithCredit', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS',
     'COLUMN', 'ALLOWESIGN'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'ALLOWBKCHECK'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'ALLOWLOAN'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'AutoApprove'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN', 'ACTIVE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'AutoOrderCard'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=InProcess, 2=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS',
     'COLUMN', 'ABE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'ACHDEBIT'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'TenNinetyNine'
go

exec sp_addextendedproperty 'MS_Description', '0=Nothing, 1=Checking, 2=Savings', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS', 'COLUMN', 'DDTYPE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'MEDICAL'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'ISCLIENTPOR'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'SIGNATURE_REQ'
go

exec sp_addextendedproperty 'MS_Description', '0=False, 1=True', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'P_HIGHLIGHTED'
go

exec sp_addextendedproperty 'MS_Description', '0=False, 1=True', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'P_SUBMIT'
go

exec sp_addextendedproperty 'MS_Description', '0=False, 1=True', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'P_SENDEMAIL'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS', 'COLUMN',
     'ALLOW_NEG_COMMISSION'
go

exec sp_addextendedproperty 'MS_Description', '1=System Default, 2=Entered Value, 3=Disabled', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS', 'COLUMN', 'AUTO_TERM_TYPE'
go

exec sp_addextendedproperty 'MS_Description', '0=Do Not Order Card, 1=Order Card', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS', 'COLUMN', 'order_blue_elite'
go

create table manifest_client_line_items
(
    id             int identity
        constraint pk_manifest_client_line_items
            primary key
                with (fillfactor = 90),
    clientid       int                                                          not null
        constraint FK_manifest_client_line_items_tbl_CLIENTS
            references tbl_CLIENTS,
    line_item_id   int                                                          not null
        constraint FK_manifest_client_line_items_manifest_line_items
            references manifest_line_items,
    position_order int                                                          not null,
    header         varchar(100)                                                 not null,
    creationdate   datetime
        constraint df_manifest_client_line_items_creationdate default getdate() not null
)
go

create index IX_tbl_CLIENTS_processor
    on tbl_CLIENTS (PROCESSOR)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_active_incl1
    on tbl_CLIENTS (ACTIVE) include (ID, MANAGER, COMPANYID, IDBusType, NAME)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_active_incl2
    on tbl_CLIENTS (ACTIVE) include (ID, ALLOWNEG, ALLOWBKCHECK, PROCESSOR, ABE, IDPayInterval, ISCLIENTPOR, NAME,
                                     ADDR1, ADDR2, CITY, STATE, ZIP, COUNTRY_CODE, NETSUITEID, program_id)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_cliguid
    on tbl_CLIENTS (client_guid)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_clsd_incl_id_nam
    on tbl_CLIENTS (CLOSED) include (ID, NAME)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_chgicschg_incl1
    on tbl_CLIENTS (CHARGEICSETUPCHARGE) include (ID, DATEFIRSTPAYMENT, ICSETUPCHARGE)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_is_demo_incl1
    on tbl_CLIENTS (IS_DEMO) include (ID, COMPANYID, NAME)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_actv_abe_isdem_crdt_incl1
    on tbl_CLIENTS (ACTIVE, ABE, IS_DEMO, CREATIONDATE) include (ID, UID, NAME, NETSUITEID)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_achdbt_incl_id
    on tbl_CLIENTS (ACHDEBIT) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENTS_allowams_incl_id
    on tbl_CLIENTS (allow_auto_master_sent) include (ID)
    with (fillfactor = 90)
go


CREATE TRIGGER [dbo].[tbl_CLIENT_Org_Cascade] ON [dbo].[tbl_CLIENTS]
AFTER UPDATE AS
BEGIN
    -- Created  2016-06-02 By Timmus
    -- Modified 2016-06-02 By Timmus
    -- Keep the org table in sync - in the future I would like to move all common fields out of Clients, Ics, etc
	-- and not replicate the data
 
    IF @@ROWCOUNT = 0 -- abort if the trigger was fired without any changes
        RETURN
 
    SET NOCOUNT ON -- do not return anything to the caller
 
    IF NOT EXISTS(SELECT * FROM inserted) OR NOT EXISTS(SELECT * FROM deleted) -- abort if the trigger was fired without any updates
        RETURN
 
    IF NOT UPDATE(NAME)
        RETURN
 
    UPDATE 
		O 
	SET 
		O.name = I.NAME, O.modified_on = GETDATE()
		-- , O.modified_by = I.???
		-- we dont have a similar concept in tbl_CLIENTS
	FROM
        orgs O
		INNER JOIN inserted I ON I.org_id = O.id
END

go

grant select on tbl_CLIENTS to receivablesmgr_uat
go

create table tbl_CLIENTSGROUPS
(
    ID           int identity
        constraint PK_tbl_ClientsGroups
            primary key,
    CID          int                                                   not null,
    GID          int                                                   not null,
    CREATIONDATE datetime
        constraint DF_tbl_ClientsGroups_CREATIONDATE default getdate() not null
)
go

grant select on tbl_CLIENTSGROUPS to receivablesmgr_uat
go

create table tbl_CLIENTS_HISTORY
(
    IDID                   int identity
        constraint PK_tbl_CLIENTS_HISTORY
            primary key
                with (fillfactor = 90),
    MODDATE                datetime
        constraint DF_tbl_CLIENTS_HISTORY_MODDATE default getdate()       not null,
    ID                     int                                            not null,
    UID                    int                                            not null,
    PAYMENTOPTIONS         int
        constraint DF_tbl_CLIENTS_HISTORY_PAYMENTOPTIONS default 0        not null,
    CHECKQUE               int                                            not null,
    ONLYCHECKS             int                                            not null,
    ALLOWNEG               int                                            not null,
    ALLOWENROLLMENT        int                                            not null,
    ALLOWESIGN             int                                            not null,
    ALLOWBKCHECK           int                                            not null,
    ALLOWLOAN              int
        constraint DF_tbl_CLIENTS_HISTORY_ALLOWLOAN default 0             not null,
    AllowNewHire           int                                            not null,
    AutoApprove            int
        constraint DF_tbl_CLIENTS_HISTORY_AutoApprove default 0           not null,
    PROCESSOR              int                                            not null,
    MANAGER                int                                            not null,
    SALES                  int
        constraint DF_tbl_CLIENTS_HISTORY_SALES default 0                 not null,
    ACTIVE                 int
        constraint DF_tbl_CLIENTS_HISTORY_ACTIVE default 1                not null,
    ASSIGNCOMMISSION       int
        constraint DF_tbl_CLIENTS_HISTORY_ASSIGNCOMMISSION default 0      not null,
    AutoOrderCard          int
        constraint DF_tbl_CLIENTS_HISTORY_AutoOrderCard default 0         not null,
    ABE                    int
        constraint DF_tbl_CLIENTS_HISTORY_ABE default 0                   not null,
    PercentBGCK            money                                          not null,
    PercentOCCACC          money
        constraint DF_tbl_CLIENTS_HISTORY_PERCENTAGE default 0            not null,
    PercentCHECKS          money
        constraint DF_tbl_CLIENTS_HISTORY_PercentCHECKS default 0         not null,
    PercentSETUP           money
        constraint DF_tbl_CLIENTS_HISTORY_PercentSETUP default 0          not null,
    PREFERENCES            int                                            not null,
    FREQUENCY              int                                            not null,
    COMPANYID              int                                            not null,
    CHECKSTYLE             int                                            not null,
    IMPORT                 int                                            not null,
    SORT                   int                                            not null,
    CLOSED                 int                                            not null,
    BANKID                 int                                            not null,
    BANKID2                int                                            not null,
    FEESCHEDULE            int,
    IDBusType              int                                            not null,
    IDPayInterval          int                                            not null,
    IDSettlements          int,
    PAYDAY1                int,
    PAYDAY2                int,
    DDTYPE                 int
        constraint DF_tbl_CLIENTS_HISTORY_DDTYPE_1 default 0              not null,
    CHARGEICSETUPCHARGE    int
        constraint DF_tbl_CLIENTS_HISTORY_CHARGEICSETUPCHARGE_1 default 0 not null,
    CHARGECHECKCHARGE      int
        constraint DF_tbl_CLIENTS_HISTORY_CHARGECHECKCHARGE_1 default 0   not null,
    MEDICAL                int                                            not null,
    CREATIONDATE           datetime                                       not null,
    DATEFIRSTPAYMENT       datetime                                       not null,
    DATELASTPAYMENT        datetime,
    FTOCCACCRATE           money                                          not null,
    PTOCCACCRATE1          money                                          not null,
    PTOCCACCRATE2          money                                          not null,
    PTOCCACCRATE           money                                          not null,
    ICSETUPCHARGE          money,
    CHECKCHARGE            money,
    ACCTNUM                varchar(50),
    ROUTINGNUM             varchar(50),
    NAME                   varchar(50)                                    not null,
    ADDR1                  varchar(50)                                    not null,
    ADDR2                  varchar(50),
    CITY                   varchar(50)                                    not null,
    STATE                  varchar(50)                                    not null,
    BASEDSTATE             varchar(50)                                    not null,
    ZIP                    varchar(50)                                    not null,
    phWORK                 varchar(50),
    phWORKEXT              varchar(50),
    phMOBILE               varchar(50),
    phPAGER                varchar(50),
    TAXID                  varchar(50),
    CONTACT                varchar(100),
    NOTES                  varchar(1000),
    FAX                    varchar(50),
    EMAIL                  varchar(50),
    CONTACT2               varchar(50),
    phWORK2                varchar(50),
    phWORKEXT2             varchar(50),
    phMOBILE2              varchar(50),
    phPAGER2               varchar(50),
    FAX2                   varchar(50),
    EMAIL2                 varchar(50),
    URL                    varchar(1000),
    CHECKAREA1             varchar(1000),
    CHECKAREA2             varchar(1000),
    CHECKAREA3             varchar(1000),
    WIRE_TO_ACCOUNT_NUMBER bigint,
    AUTO_TERM_TYPE         int
        constraint DF_tbl_CLIENTS_HISTORY_AUTO_TERM_TYPE default 1        not null,
    AUTO_TERM_DAYS         int
        constraint DF_tbl_CLIENTS_HISTORY_AUTO_TERM_DAYS default 90       not null,
    dot_number             varchar(20)
)
go

exec sp_addextendedproperty 'MS_Description', '0=Allow DD or TC, 1=No DD or TC, 2=Only TC', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS_HISTORY', 'COLUMN', 'PAYMENTOPTIONS'
go

exec sp_addextendedproperty 'MS_Description', '0=PrintAll, 1=Just Checks', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS_HISTORY', 'COLUMN', 'ONLYCHECKS'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS_HISTORY', 'COLUMN',
     'ALLOWENROLLMENT'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=NoCredit, 2=WithCredit', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS_HISTORY', 'COLUMN', 'ALLOWESIGN'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS_HISTORY', 'COLUMN',
     'ALLOWBKCHECK'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS_HISTORY', 'COLUMN',
     'ALLOWLOAN'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS_HISTORY', 'COLUMN',
     'ACTIVE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS_HISTORY', 'COLUMN',
     'AutoOrderCard'
go

exec sp_addextendedproperty 'MS_Description', '0=Nothing, 1=Checking, 2=Savings', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENTS_HISTORY', 'COLUMN', 'DDTYPE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENTS_HISTORY', 'COLUMN',
     'MEDICAL'
go

create table tbl_CLIENT_CONTACTS
(
    ID             int identity
        constraint PK_tbl_CLIENT_CONTACTS
            primary key,
    CONTACT_TYPEID int                                                   not null,
    CLIENTID       int                                                   not null
        constraint FK_tbl_CLIENT_CONTACTS_tbl_CLIENTS
            references tbl_CLIENTS,
    CREATIONDATE   datetime
        constraint DF_tbl_CLIENT_CONTACTS_CREATIONDATE default getdate() not null,
    CONTACT        varchar(100)                                          not null,
    phWORK         varchar(100),
    phWORK_EXT     varchar(100),
    phMOBILE       varchar(100),
    phPAGER        varchar(100),
    FAX            varchar(100),
    EMAIL          varchar(200),
    ADDRESS        varchar(7000)
)
go

create table tbl_CLIENT_SCREENING_CONFIG
(
    ID           int identity
        constraint PK_tbl_ClientConfig
            primary key,
    CLIENTID     int                                    not null,
    ALLOWMVR     int
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_ALLOWMVR default 1,
    ALLOWCBC     int
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_ALLOWCBC default 1,
    MVRID        int,
    CBCID        int,
    MVRAMT       decimal(18, 2),
    CBCAMT       decimal(18, 2),
    USESPACKAGE  int,
    STATUS       int
        constraint DF_tbl_ClientConfig_status default 1 not null,
    PACKAGEID    int,
    CLIENTTYPE   int,
    CREATIONDATE datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_CREATIONDATE default getdate(),
    MODIFYDATE   datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_MODIFYDATE default getdate()
)
go

create table tbl_CLIENT_SCREENING_CONFIG_CUSTOM_RATES
(
    ID               int identity
        constraint PK_tbl_CLIENT_SCREENING_CONFIG_CUSTOM_RATES
            primary key,
    CLIENTID         int                                                                      not null,
    CLIENTLOCATIONID int,
    BGTYPE           varchar(20),
    ZONE             varchar(50),
    STATE            varchar(20),
    AMT              decimal(18, 2),
    CUSTOMRATETYPE   int
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_CUSTOM_RATES_CUSTOMRATETYPE default 0       not null,
    CREATIONDATE     datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_CUSTOM_RATES_CREATIONDATE default getdate() not null,
    MODIFYDATE       datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_CUSTOM_RATES_MODIFYDATE default getdate()   not null
)
go

create table tbl_CLIENT_SCREENING_CONFIG_LOCATIONS
(
    ID               int identity
        constraint PK_tbl_CLIENT_LOCATIONS_CONFIG
            primary key,
    CLIENTID         int not null,
    CLIENTLOCATIONID int not null,
    CLIENTTYPEID     int not null,
    CREATIONDATE     datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_LOCATIONS_CREATIONDATE default getdate(),
    MODIFYDATE       datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_LOCATIONS_MODIFYDATE default getdate(),
    STATUS           int
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_LOCATIONS_STATUS default 1
)
go

create table tbl_CLIENT_SCREENING_CONFIG_PACKAGES
(
    ID           int identity
        constraint PK_tbl_CLIENT_SCREENING_CONFIG_PACKAGES
            primary key,
    PACKAGE      varchar(50)                                                              not null,
    CREATIONDATE datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_PACKAGES_CREATIONDATE default getdate() not null,
    MODIFYDATE   datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_PACKAGES_MODIFYDATE default getdate()   not null
)
go

create table tbl_CLIENT_SCREENING_CONFIG_PACKAGES_ZONE_RATES
(
    ID           int identity
        constraint PK_tbl_CLIENT_SCREENING_CONFIG_PACKAGES_ZONE_RATES
            primary key,
    PACKAGEID    int                                                                                 not null,
    ZONE         varchar(20)                                                                         not null,
    TYPE         varchar(50)                                                                         not null,
    AMT          decimal(18, 2)                                                                      not null,
    CREATIONDATE datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_PACKAGES_ZONE_RATES_CREATIONDATE default getdate() not null,
    MODIFYDATE   datetime
        constraint DF_tbl_CLIENT_SCREENING_CONFIG_PACKAGES_ZONE_RATES_MODIFYDATE default getdate()   not null
)
go

create table tbl_CLIENT_SCREENING_CONFIG_TYPES
(
    ID         int identity
        constraint PK_tbl_ClientTypes
            primary key,
    CLIENTTYPE varchar(50) not null
)
go

create table tbl_COMPANIES
(
    ID                  int identity
        constraint PK_tbl_Company
            primary key
                with (fillfactor = 90),
    OFFICE              varchar(50)                                not null,
    COMPANYNAME         varchar(50)                                not null,
    ADDRESS1            varchar(50)                                not null,
    ADDRESS2            varchar(50),
    CITY                varchar(50)                                not null,
    STATE               varchar(50)                                not null,
    ZIP                 varchar(50)                                not null,
    taxid               varchar(50)
        constraint DF_tbl_Companies_taxid default ''               not null,
    phone               varchar(50)
        constraint DF_tbl_Companies_phone default ''               not null,
    partner_AppClientId varchar(100)
        constraint DF_tbl_Companies_partner_AppClientId default '' not null
)
go

create table tbl_CONTACT_TYPES
(
    ID           int identity
        constraint PK_tbl_CONTACT_TYPES
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_CONTACT_TYPES_CREATIONDATE default getdate() not null,
    CONTACT_TYPE varchar(100)                                          not null
)
go

create table tbl_CalAppointments
(
    UniqueID       int identity
        constraint PK_tbl_CalAppointments
            primary key,
    Type           int,
    StartDate      datetime,
    EndDate        datetime,
    AllDay         bit,
    Subject        nvarchar(100),
    Location       nvarchar(50),
    Description    ntext,
    Status         int,
    Label          int,
    ReminderInfo   ntext,
    RecurrenceInfo ntext,
    UserID         nvarchar(200)
)
go

create table tbl_CheckItemSPLs
(
    ID           int identity
        constraint PK_tbl_CheckItemSPLs
            primary key,
    CHECKITEMID  int                                                   not null,
    CREATIONDATE datetime
        constraint DF_tbl_CheckItemSPLs_CREATIONDATE default getdate() not null,
    CaseNumber   varchar(100)                                          not null,
    FIPS         varchar(100)                                          not null,
    LNAME        varchar(100)                                          not null,
    FNAME        varchar(100)                                          not null,
    SSN          varchar(100)                                          not null,
    PAYDATE      varchar(100)                                          not null
)
go

create table tbl_ClientCategoryPriorities
(
    ID           int identity
        constraint PK_tbl_ClientCategoryPriorities
            primary key,
    CLIENTID     int                                                              not null,
    CATEGORYID   int                                                              not null,
    PRIORITY     int                                                              not null,
    CREATIONDATE datetime
        constraint DF_tbl_ClientCategoryPriorities_CREATIONDATE default getdate() not null
)
go

create table tbl_ClientFeeBilling
(
    ID             int identity
        constraint PK_tbl_ClientFeeBilling
            primary key,
    BILLED         int
        constraint DF_tbl_ClientFeeBilling_BILLED default 0               not null,
    VOID           int
        constraint DF_tbl_ClientFeeBilling_VOID default 0                 not null,
    BILLEDDATE     datetime,
    VOIDDATE       datetime,
    CREATIONDATE   datetime
        constraint DF_tbl_ClientFeeBilling_CREATIONDATE default getdate() not null,
    CLIENTID       nvarchar(50),
    ICID           nvarchar(50),
    UserId         uniqueidentifier                                       not null,
    LastName       nvarchar(255),
    FirstName      nvarchar(255),
    ActivationCode nvarchar(50),
    Started        datetime                                               not null,
    PackageName    nvarchar(255),
    InstanceType   nvarchar(max)                                          not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ClientFeeBilling', 'COLUMN',
     'BILLED'
go

exec sp_addextendedproperty 'MS_Description', '-1=Prepare to Void, 0=Default, 1=Voided', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ClientFeeBilling', 'COLUMN', 'VOID'
go

create index IX_tbl_ClientFeeBilling_billed_incl_cliid
    on tbl_ClientFeeBilling (BILLED) include (CLIENTID)
    with (fillfactor = 90)
go

create table tbl_ClientParameters
(
    ID         int identity
        constraint PK_ClientParameters_ID
            primary key,
    ClientID   int          not null,
    ParamGroup varchar(255) not null,
    ParamName  varchar(255) not null,
    ParamValue varchar(255)
)
go

create unique index IX_CP_ClientIDGroupName
    on tbl_ClientParameters (ClientID, ParamGroup, ParamName)
go

create table tbl_DD2TC
(
    ID           int identity
        constraint PK_tbl_DD2TC
            primary key,
    CLIENTID     int                                                                               not null,
    PROCESS      int
        constraint DF_tbl_DD2TC_PROCESS default 0                                                  not null,
    TYPE         int                                                                               not null,
    INVOICEID    int
        constraint DF_tbl_DD2TC_INVOICEID default 0                                                not null,
    PROCESSDATE  datetime,
    FILEDATE     datetime
        constraint DF_tbl_DD2TC_FILEDATE default CONVERT([varchar](50), datepart(month, getdate())) + '/' +
                                                 CONVERT([varchar](50), datepart(day, getdate())) + '/' +
                                                 CONVERT([varchar](50), datepart(year, getdate())) not null,
    CREATIONDATE datetime
        constraint DF_tbl_DD2TC_CREATIONDATE default getdate()                                     not null,
    AMT          money                                                                             not null,
    SEQUENCE     varchar(50)                                                                       not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_DD2TC', 'COLUMN', 'PROCESS'
go

exec sp_addextendedproperty 'MS_Description', '1=Direct Deposit, 2=Transcard', 'SCHEMA', 'dbo', 'TABLE', 'tbl_DD2TC',
     'COLUMN', 'TYPE'
go

create index IX_tbl_DD2TC_process
    on tbl_DD2TC (PROCESS)
    with (fillfactor = 90)
go

create index IX_tbl_DD2TC_type_fldt_seq_incl1
    on tbl_DD2TC (TYPE, FILEDATE, SEQUENCE) include (ID, CLIENTID, INVOICEID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_DD2TC_invid
    on tbl_DD2TC (INVOICEID)
    with (fillfactor = 90)
go

create table tbl_DDDays
(
    DAYS int not null,
    id   int identity
        constraint PK_tbl_DDDays_ID
            primary key
)
go

create table tbl_DDLOG
(
    ID           int identity
        constraint PK_tbl_DDLog
            primary key,
    BANKID       int                                           not null,
    NUMBER       int
        constraint DF_tbl_DDLOG_NUMBER default 0               not null,
    CREATIONDATE datetime
        constraint DF_tbl_DDLog_CREATIONDATE default getdate() not null,
    LETTER       varchar(50)                                   not null
)
go

create table tbl_DDLOGFILE
(
    ID           int identity
        constraint PK_tbl_DDLOGFILE
            primary key,
    BANKID       int                                               not null,
    LETTERID     int                                               not null,
    CREATIONDATE datetime
        constraint DF_tbl_DDLOGFILE_CREATIONDATE default getdate() not null,
    FILENAME     varchar(50)                                       not null
)
go

create table tbl_DDTEMPVALUES
(
    ID      int identity
        constraint PK_tbl_DDTEMPVALUES
            primary key,
    IDVALUE int not null
)
go

create table tbl_DEDUCTIONTYPES
(
    ID            int identity
        constraint PK_tbl_DEDUCTIONTYPES
            primary key
                with (fillfactor = 90),
    DEDUCTIONTYPE varchar(50) not null
)
go

create table tbl_DNC
(
    ID           int identity
        constraint PK_tbl_DNC
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_DNC_CREATIONDATE default getdate() not null,
    DNC          varchar(50)                                 not null
)
go

create table tbl_DOCUMENT_CATEGORYS
(
    ID           int identity
        constraint PK_tbl_DOCUMENT_CATEGORYS
            primary key,
    UID          int                                                        not null,
    ACTIVE       int
        constraint DF_tbl_DOCUMENT_CATEGORYS_ACTIVE default 1               not null,
    CREATIONDATE datetime
        constraint DF_tbl_DOCUMENT_CATEGORYS_CREATIONDATE default getdate() not null,
    CATEGORY     varchar(200)                                               not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_DOCUMENT_CATEGORYS',
     'COLUMN', 'ACTIVE'
go

create table tbl_DODEDUCTIONS_REMAINDER
(
    ID                int identity
        constraint PK_aaaaaa
            primary key
                with (fillfactor = 80),
    UID               int                                   not null,
    BANKID            int                                   not null,
    ICID              int                                   not null,
    MASTERDEDUCTIONID int                                   not null,
    CREATIONDATE      datetime
        constraint DF_aaaaaa_CREATIONDATE default getdate() not null,
    AMT               money                                 not null,
    DESCR             varchar(1000)                         not null
)
go

create table tbl_DODEDUCTIONS_TEMP
(
    ID                int identity
        constraint PK_tbl_DODEDUCTIONS_TEMP
            primary key,
    IMPORTED          int
        constraint DF_tbl_DODEDUCTIONS_TEMP_IMPORTED default 0             not null,
    CUT               int
        constraint DF_tbl_DODEDUCTIONS_TEMP_CUT default 0                  not null,
    CUTDD             int
        constraint DF_tbl_DODEDUCTIONS_TEMP_CUTDD default 0                not null,
    UID               int                                                  not null,
    BANKID            int                                                  not null,
    ICID              int                                                  not null,
    MASTERDEDUCTIONID int                                                  not null,
    CREATIONDATE      datetime
        constraint DF_tbl_DODEDUCTIONS_TEMP_CREATIONDATE default getdate() not null,
    AMT               money                                                not null,
    DESCR             varchar(1000)                                        not null,
    invoiceid         int,
    transactionid     int
)
go

exec sp_addextendedproperty 'MS_Description', '0=not imported, 1=imported', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_DODEDUCTIONS_TEMP', 'COLUMN', 'IMPORTED'
go

create index IX_tbl_DODEDUCTIONS_TEMP_cut_bnkid_incl1
    on tbl_DODEDUCTIONS_TEMP (CUT, BANKID) include (ID, ICID, MASTERDEDUCTIONID, CREATIONDATE, AMT, DESCR, invoiceid)
    with (fillfactor = 90)
go

create index IX_tbl_DODEDUCTIONS_TEMP_imptd_bankid_mastdedid_incl1
    on tbl_DODEDUCTIONS_TEMP (IMPORTED, BANKID, MASTERDEDUCTIONID) include (CUT, CUTDD, CREATIONDATE, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_DODEDUCTIONS_TEMP_cut_cutdd_bnkid_mastdedid_incl1
    on tbl_DODEDUCTIONS_TEMP (CUT, CUTDD, BANKID, MASTERDEDUCTIONID) include (ID, ICID, AMT, DESCR, transactionid)
    with (fillfactor = 90)
go

create index IX_tbl_DODEDUCTIONS_TEMP_cutdd_bnkid_incl1
    on tbl_DODEDUCTIONS_TEMP (CUTDD, BANKID) include (ID, ICID, MASTERDEDUCTIONID, CREATIONDATE, AMT, DESCR, invoiceid)
    with (fillfactor = 90)
go

create index IX_tbl_DODEDUCTIONS_TEMP_cut_cutdd_mastdedid_incl_bankid_amt
    on tbl_DODEDUCTIONS_TEMP (CUT, CUTDD, MASTERDEDUCTIONID) include (BANKID, AMT)
    with (fillfactor = 90)
go

create table tbl_DODEDUCTIONTRAN
(
    ID                int identity
        constraint PK_tbl_DODEDUCTIONTRAN
            primary key,
    USED              int
        constraint DF_tbl_DODEDUCTIONTRAN_USED default 0                 not null,
    MASTERDEDUCTIONID int                                                not null,
    TRANID            int                                                not null,
    DoDeductionTempID int
        constraint DF_tbl_DODEDUCTIONTRAN_DoDeductionTempID default 0    not null,
    CREATIONDATE      datetime
        constraint DF_tbl_DODEDUCTIONTRAN_CREATIONDATE default getdate() not null
)
go

create index ix_tbl_dodeductiontran_dodeductiontempid
    on tbl_DODEDUCTIONTRAN (DoDeductionTempID)
    with (fillfactor = 90)
go

create index IX_tbl_DODEDUCTIONTRAN_TRANID
    on tbl_DODEDUCTIONTRAN (TRANID)
    with (fillfactor = 90)
go

create index IX_tbl_DODEDUCTIONTRAN_used_mastdedid_incl1
    on tbl_DODEDUCTIONTRAN (USED, MASTERDEDUCTIONID) include (ID, TRANID)
    with (fillfactor = 90)
go

create index IX_tbl_DODEDUCTIONTRAN_mastdedid_incl_id_used
    on tbl_DODEDUCTIONTRAN (MASTERDEDUCTIONID) include (ID, USED)
    with (fillfactor = 90)
go

create table tbl_DURATIONTYPE
(
    ID      int identity
        constraint PK_tbl_DURATIONTYPE
            primary key
                with (fillfactor = 90),
    DURTYPE varchar(50) not null
)
go

create table tbl_DispatchCredentials
(
    ID           int identity
        constraint PK_tbl_DispatchCredentials
            primary key,
    CLIENTID     int                                                         not null,
    TAB          int
        constraint DF_tbl_DispatchCredentials_TAB default 0                  not null,
    CREATIONDATE datetime
        constraint DF_tbl_DispatchCredentials_CREATIONDATE default getdate() not null,
    SERVER       varchar(100)                                                not null,
    DB           varchar(100)                                                not null,
    USERNAME     varchar(100)                                                not null,
    PASSWORD     varchar(100)                                                not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Generic Spreadsheet, 1=BeavEx, 2=Keywords', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_DispatchCredentials', 'COLUMN', 'TAB'
go

create table tbl_DispatchUsers
(
    ID           int identity
        constraint PK_tbl_DispatchUsers
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_DispatchUsers_CREATIONDATE default getdate() not null,
    STRID        varchar(200)                                          not null,
    NAME         varchar(200)                                          not null
)
go

create table tbl_DispatchUsersCredentials
(
    ID           int identity
        constraint PK_tbl_DispatchUsersCredentials
            primary key,
    UID          int                                                              not null
        constraint FK_tbl_DispatchUsersCredentials_tbl_DispatchUsers
            references tbl_DispatchUsers,
    DCID         int                                                              not null
        constraint FK_tbl_DispatchUsersCredentials_tbl_DispatchCredentials
            references tbl_DispatchCredentials,
    CREATIONDATE datetime
        constraint DF_tbl_DispatchUsersCredentials_CREATIONDATE default getdate() not null
)
go

create table tbl_DoDeductionValues
(
    ID           int identity
        constraint PK_tbl_DoDeductionValues
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_DoDeductionValues_CREATIONDATE default getdate() not null,
    MODIFYDATE   datetime                                                  not null,
    ITEM         varchar(50)                                               not null,
    VALUE        varchar(max)
)
go

create table tbl_EMAIL
(
    EMAILID        int identity
        constraint PK_Email
            primary key,
    ATDID          int
        constraint DF_tbl_EMAIL_ATDID default 0         not null,
    UID            int                                  not null,
    CLIENTID       int                                  not null,
    CREATIONDATE   datetime
        constraint DF_Email_TIMESTAMP default getdate() not null,
    SENT           int                                  not null,
    FETCHED        int
        constraint DF_Email_FETCHED default 0           not null,
    FROMNAME       varchar(100)                         not null,
    FROMADDRESS    varchar(100)                         not null,
    RECIPIENTNAME  varchar(100)                         not null,
    RECIPIENTEMAIL varchar(100)                         not null,
    SUBJECT        varchar(200),
    BODYTEXT       text
)
go

create table tbl_EMAIL_NEW
(
    ID             int identity
        constraint PK_tbl_EMAIL_NEW
            primary key,
    TYPE           int                                             not null,
    SENT           int
        constraint DF_tbl_Email_New_SENT default 0                 not null,
    TRIED          int
        constraint DF_tbl_Email_New_FETCHED default 0              not null,
    CREATIONDATE   datetime
        constraint DF_tbl_Email_New_CREATIONDATE default getdate() not null,
    FROMNAME       varchar(100)                                    not null,
    FROMADDRESS    varchar(100)                                    not null,
    RECIPIENTNAME  varchar(100)                                    not null,
    RECIPIENTEMAIL varchar(100)                                    not null,
    SUBJECT        varchar(200)                                    not null,
    BODYTEXT       text                                            not null
)
go

create table tbl_ENROLLMENT
(
    ID              int identity
        constraint PK_tbl_ENROLLMENT
            primary key,
    CBASE           int
        constraint DF_tbl_ENROLLMENT_CBASE default 0                not null,
    CLEARSTAR       int
        constraint DF_tbl_ENROLLMENT_CLEARSTAR default 0            not null,
    STATUS          int
        constraint DF_tbl_ENROLLMENT_STATUS default 0               not null,
    UID             int                                             not null,
    CLIENTID        int                                             not null,
    CREATIONDATE    datetime
        constraint DF_tbl_ENROLLMENT_CREATIONDATE default getdate() not null,
    DOB             datetime                                        not null,
    BEAVEX_LOCATION varchar(100),
    FNAME           varchar(100)                                    not null,
    LNAME           varchar(100)                                    not null,
    SSN             varchar(200)                                    not null,
    MNAME           varchar(100),
    SEX             varchar(100),
    ADDRESS1        varchar(100),
    ADDRESS2        varchar(100),
    CITY            varchar(100),
    STATE           varchar(100),
    ZIP             varchar(100),
    HOMEPHONE       varchar(100),
    CELLPHONE       varchar(100),
    MAKE            varchar(100),
    MODEL           varchar(100),
    TYPE            varchar(100),
    VYEAR           varchar(100),
    MILES           varchar(100)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Pass, 3=Fail', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ENROLLMENT',
     'COLUMN', 'CLEARSTAR'
go

exec sp_addextendedproperty 'MS_Description', '0=Active, 1=Inactive', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ENROLLMENT',
     'COLUMN', 'STATUS'
go

create table tbl_ESIGNAUDITCONDITIONS
(
    ID           int identity
        constraint PK_tbl_ESIGNAUDITCONDITIONS
            primary key
                with (fillfactor = 80),
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNAUDITCONDITIONS_CREATIONDATE default getdate() not null,
    ITEM         varchar(100)                                                 not null
)
go

create table tbl_ESIGNAUDITKEYS
(
    ID           int identity
        constraint PK_tbl_ESIGNAUDITKEYS
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNAUDITKEYS_CREATIONDATE default getdate() not null,
    ESIGNKEY     varchar(500)                                           not null
)
go

create table tbl_ESIGNAUDIT
(
    ID           int identity
        constraint PK_tbl_ESIGNAUDIT
            primary key,
    EAC          int                                                not null
        constraint FK_tbl_ESIGNAUDIT_tbl_ESIGNAUDITCONDITIONS
            references tbl_ESIGNAUDITCONDITIONS
            on update cascade on delete cascade,
    EAK          int                                                not null
        constraint FK_tbl_ESIGNAUDIT_tbl_ESIGNAUDITKEYS
            references tbl_ESIGNAUDITKEYS
            on update cascade on delete cascade,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNAUDIT_CREATIONDATE default getdate() not null,
    AUDIT        varchar(500)
)
go

create index IX_tbl_ESIGNAUDIT_eac_incl_eak_audit
    on tbl_ESIGNAUDIT (EAC) include (EAK, AUDIT)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNAUDIT_eac_audit
    on tbl_ESIGNAUDIT (EAC, AUDIT)
    with (fillfactor = 90)
go

create table tbl_ESIGNCLIENTLOCATIONLINK
(
    ID           int identity
        constraint PK_tbl_ESIGNCLIENTLOCATIONLINK
            primary key,
    MASTERCLIENT int                                                             not null
        constraint FK_tbl_ESIGNCLIENTLOCATIONLINK_tbl_CLIENTS
            references tbl_CLIENTS,
    CLIENTID     int                                                             not null,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNCLIENTLOCATIONLINK_CREATIONDATE default getdate() not null
)
go

create table tbl_ESIGNICUSERS
(
    ID               int identity
        constraint PK_tbl_ESIGNICUSERS
            primary key,
    ACTIVE           int
        constraint DF_tbl_ESIGNICUSERS_ACTIVE default 0               not null,
    GENDER           int,
    LOGINCOUNT       int
        constraint DF_tbl_ESIGNICUSERS_LOGINCOUNT default 0           not null,
    LASTLOGIN        datetime
        constraint DF_tbl_ESIGNICUSERS_LASTLOGIN default getdate()    not null,
    CREATIONDATE     datetime
        constraint DF_tbl_ESIGNICUSERS_CREATIONDATE default getdate() not null,
    DOB              datetime,
    NETSETTLEMENT    money
        constraint DF_tbl_ESIGNICUSERS_NETSETTLEMENT_1 default 0      not null,
    USERNAME         varchar(100)                                     not null,
    PASSWORD         varchar(100)                                     not null,
    FNAME            varchar(100),
    LNAME            varchar(100),
    SSN              varchar(100),
    EMAIL            varchar(200),
    BillingFirstName varchar(100),
    BillingLastName  varchar(100),
    BillingAddress   varchar(100),
    BillingCity      varchar(100),
    BillingState     varchar(100),
    BillingZip       varchar(100),
    CreditType       int
        constraint DF_tbl_ESIGNICUSERS_CreditType default 0           not null,
    CreditNumber     varchar(200),
    CreditCVV        varchar(200),
    CreditExpMonth   varchar(200),
    CreditExpYear    varchar(200)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNICUSERS', 'COLUMN',
     'ACTIVE'
go

exec sp_addextendedproperty 'MS_Description', '0=Male, 1=Female', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNICUSERS',
     'COLUMN', 'GENDER'
go

exec sp_addextendedproperty 'MS_Description', '0=Not Setup, 1=Visa, 2=Mastercard, 3=AE, 4=Discover', 'SCHEMA', 'dbo',
     'TABLE', 'tbl_ESIGNICUSERS', 'COLUMN', 'CreditType'
go

create index _dta_index_tbl_ESIGNICUSERS_6_1275359808__K2_K12_K13_1_6_7_9_10_14
    on tbl_ESIGNICUSERS (ACTIVE, LNAME, SSN) include (ID, CREATIONDATE, DOB, USERNAME, PASSWORD, EMAIL)
    with (fillfactor = 90)
go

create table tbl_ESIGNLOGIN
(
    ID           int identity
        constraint PK_tbl_ESIGNLOGIN
            primary key,
    TYPE         int                                                not null,
    UID          int                                                not null,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNLOGIN_CREATIONDATE default getdate() not null,
    IPADDRESS    varchar(100)                                       not null,
    BROWSER      varchar(1000)                                      not null
)
go

exec sp_addextendedproperty 'MS_Description', '1=CLIENT, 2=IC, 3=Equinox', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNLOGIN',
     'COLUMN', 'TYPE'
go

create table tbl_ESIGNTERMINALS
(
    ID           int identity
        constraint PK_tbl_ESIGNTERMINALS
            primary key,
    ACTIVE       int
        constraint DF_tbl_ESIGNTERMINALS_ACTIVE default 1               not null,
    CLIENTID     int                                                    not null,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNTERMINALS_CREATIONDATE default getdate() not null,
    TERMINAL     varchar(100)                                           not null
)
go

create table tbl_ESIGNTERMINALLOCATIONS
(
    ID             int identity
        constraint PK_tbl_ESIGNTERMINALLOCATIONS
            primary key,
    TID            int                                                          not null
        constraint FK_tbl_ESIGNTERMINALLOCATIONS_tbl_ESIGNTERMINALS
            references tbl_ESIGNTERMINALS,
    CLIENTID       int                                                          not null,
    SETTLEMENTLINK int                                                          not null,
    ASSIGNADDENDUM int                                                          not null,
    ACTIVE         int
        constraint DF_tbl_ESIGNTERMINALLOCATIONS_ACTIVE default 1               not null,
    tGUID          uniqueidentifier
        constraint DF_tbl_ESIGNTERMINALLOCATIONS_tGUID default newid()          not null,
    CREATIONDATE   datetime
        constraint DF_tbl_ESIGNTERMINALLOCATIONS_CREATIONDATE default getdate() not null,
    LOCATION       varchar(100)                                                 not null,
    EMAIL          varchar(200),
    USERNAME       varchar(100),
    PASSWORD       varchar(100),
    CUSTOMFIELD1   varchar(100),
    CUSTOMFIELD2   varchar(100)
)
go

create table tbl_ESIGNENROLLMENT
(
    ID                           int identity
        constraint PK_tbl_ESIGNENROLLMENT
            primary key,
    ICID                         int
        constraint DF_tbl_ESIGNENROLLMENT_ICID default 0                 not null,
    CBASE                        int
        constraint DF_tbl_ESIGNENROLLMENT_CBASE default 0                not null,
    CLEARSTAR                    int
        constraint DF_tbl_ESIGNENROLLMENT_CLEARSTAR default 0            not null,
    STATUS                       int
        constraint DF_tbl_ESIGNENROLLMENT_STATUS default 0               not null,
    STATUS_NEW                   int
        constraint DF_tbl_ESIGNENROLLMENT_STATUS_NEW default 0           not null,
    STATUS_MVR                   int
        constraint DF_tbl_ESIGNENROLLMENT_STATUS_MVR default 0           not null,
    STATUS_CBC                   int
        constraint DF_tbl_ESIGNENROLLMENT_STATUS_CBC default 0           not null,
    SALE_MVR                     int
        constraint DF_tbl_ESIGNENROLLMENT_SALE_MVR default 0             not null,
    SALE_CBC                     int
        constraint DF_tbl_ESIGNENROLLMENT_SALE_CBC default 0             not null,
    NEG                          int
        constraint DF_tbl_ESIGNENROLLMENT_NEG default 0                  not null,
    NAL                          int
        constraint DF_tbl_ESIGNENROLLMENT_NAL default 0                  not null,
    MAN_CRED_GREEN               int
        constraint DF_tbl_ESIGNENROLLMENT_MAN_CRED_GREEN default 0       not null,
    LID                          int                                     not null
        constraint FK_tbl_ESIGNENROLLMENT_tbl_ESIGNTERMINALLOCATIONS
            references tbl_ESIGNTERMINALLOCATIONS,
    CLIENTID                     int                                     not null
        constraint FK_tbl_ESIGNENROLLMENT_tbl_CLIENTS
            references tbl_CLIENTS,
    SEX                          int                                     not null,
    CLASS                        int
        constraint DF_tbl_ESIGNENROLLMENT_CLASS_1 default 0              not null,
    LOADV                        int
        constraint DF_tbl_ESIGNENROLLMENT_LOADV_1 default 0              not null,
    ESIGNID                      int
        constraint DF_tbl_ESIGNENROLLMENT_ESIGNID default 0              not null,
    ESIGNCOMPLETE                int                                     not null,
    BYPASS                       int
        constraint DF_tbl_ESIGNENROLLMENT_BYPASS default 0               not null,
    DEBITCARD                    int
        constraint DF_tbl_ESIGNENROLLMENT_DEBITCARD_1 default 0          not null,
    DDTYPE                       int
        constraint DF_tbl_ESIGNENROLLMENT_DDTYPE_1 default 0             not null,
    FSTYLE                       int,
    EAK                          int,
    CALL_COUNT                   int
        constraint DF_tbl_ESIGNENROLLMENT_CALL_COUNT default 0           not null,
    LASTCALLDATE                 datetime,
    NEGDATE                      datetime
        constraint DF_tbl_ESIGNENROLLMENT_NEGDATE default getdate()      not null,
    CREATIONDATE                 datetime
        constraint DF_tbl_ESIGNENROLLMENT_CREATIONDATE default getdate() not null,
    DOB                          datetime                                not null,
    EKEY                         varchar(100),
    CLEARSTARRETURN              varchar(1000),
    CLEARSTAR_MVR                varchar(1000),
    CLEARSTAR_CBC                varchar(1000),
    FLAT                         varchar(50),
    PER                          varchar(50),
    ROUTING                      varchar(100),
    ACCOUNT                      varchar(100),
    FNAME                        varchar(100)                            not null,
    MNAME                        varchar(100),
    LNAME                        varchar(100)                            not null,
    SSN                          varchar(100)                            not null,
    HOMEPHONE                    varchar(100)                            not null,
    CELLPHONE                    varchar(100),
    ADDRESS1                     varchar(100)                            not null,
    ADDRESS2                     varchar(100),
    CITY                         varchar(100)                            not null,
    STATE                        varchar(50)                             not null,
    ZIP                          varchar(50)                             not null,
    DL                           varchar(100)                            not null,
    DLSTATE                      varchar(50)                             not null,
    VYEAR                        int
        constraint DF_tbl_ESIGNENROLLMENT_VYEAR default 0                not null,
    MAKE                         varchar(50),
    MODEL                        varchar(50),
    MILES                        int
        constraint DF_tbl_ESIGNENROLLMENT_MILES default 0,
    IDNUMBER                     varchar(50),
    GVW                          varchar(50),
    TYPE                         varchar(50),
    TYPEOTHER                    varchar(50),
    BUSINESS                     varchar(100),
    ENTITY                       int
        constraint DF_tbl_ESIGNENROLLMENT_ENTITY default 0               not null,
    EIN                          varchar(100),
    LICENSENUMBER                varchar(50),
    BENNAME                      varchar(100),
    BENRELATION                  varchar(50),
    BENADDRESS                   varchar(100),
    BENCITY                      varchar(100),
    BENSTATE                     varchar(50),
    BENZIP                       varchar(50),
    COM1                         varchar(50),
    COM2                         varchar(50),
    COM3                         varchar(50),
    COM4                         varchar(50),
    COM5                         varchar(50),
    BillingFirstName             varchar(100),
    BillingLastName              varchar(100),
    BillingAddress               varchar(100),
    BillingCity                  varchar(100),
    BillingState                 varchar(100),
    BillingZip                   varchar(100),
    CreditType                   int
        constraint DF_tbl_ESIGNENROLLMENT_CreditType default 0           not null,
    CreditNumber                 varchar(200),
    CreditCVV                    varchar(200),
    CreditExpMonth               varchar(200),
    CreditExpYear                varchar(200),
    SUBBACKUP                    int
        constraint DF_tbl_ESIGNENROLLMENT_SUBBACKUP default (-1)         not null,
    SB_NAME                      varchar(50),
    SB_NUMBER1                   varchar(50),
    SB_NUMBER2                   varchar(50),
    SB_NOTES                     varchar(100),
    PER1                         int
        constraint DF_tbl_ESIGNENROLLMENT_PER1 default 0                 not null,
    PER2                         int
        constraint DF_tbl_ESIGNENROLLMENT_PER2 default 0                 not null,
    PER3                         int
        constraint DF_tbl_ESIGNENROLLMENT_PER3 default 0                 not null,
    PER4                         int
        constraint DF_tbl_ESIGNENROLLMENT_PER4 default 0                 not null,
    PER5                         int
        constraint DF_tbl_ESIGNENROLLMENT_PER5 default 0                 not null,
    ExternalUserId               uniqueidentifier,
    ExternalEnrollmentId         uniqueidentifier,
    ExternalEnrollmentDetails    varchar(512),
    ModifyDate                   datetime,
    Email                        varchar(100),
    Country                      varchar(50),
    County                       varchar(100),
    PaymentOption                int,
    DDCountry                    varchar(50),
    BusinessType                 varchar(50),
    BusinessName2                varchar(100),
    BusinessLLCTaxClassification varchar(50),
    BusinessTypeOther            varchar(100),
    BusinessAddress1             varchar(100),
    BusinessAddress2             varchar(100),
    BusinessCity                 varchar(100),
    BusinessState                varchar(50),
    BusinessZip                  varchar(50),
    BusinessCountry              varchar(50),
    BenCountry                   varchar(50),
    EnrollmentType               int,
    BackgroundScreeningMode      int,
    ACTIONSTATUS                 int
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Pass, 3=Fail', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ESIGNENROLLMENT', 'COLUMN', 'CLEARSTAR'
go

exec sp_addextendedproperty 'MS_Description', '0=Active, 1=Inactive, 2=Cannot Verify', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ESIGNENROLLMENT', 'COLUMN', 'STATUS'
go

exec sp_addextendedproperty 'MS_Description', '0=N/A, 1=Yes, 2=No', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNENROLLMENT',
     'COLUMN', 'STATUS_MVR'
go

exec sp_addextendedproperty 'MS_Description', '0=N/A, 1=Yes, 2=No', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNENROLLMENT',
     'COLUMN', 'STATUS_CBC'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Setup Deduction', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ESIGNENROLLMENT', 'COLUMN', 'NAL'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNENROLLMENT', 'COLUMN',
     'MAN_CRED_GREEN'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNENROLLMENT', 'COLUMN',
     'ESIGNCOMPLETE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNENROLLMENT', 'COLUMN',
     'BYPASS'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ESIGNENROLLMENT', 'COLUMN',
     'DEBITCARD'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Checking, 2=Savings', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ESIGNENROLLMENT', 'COLUMN', 'DDTYPE'
go

exec sp_addextendedproperty 'MS_Description', '0=Not Setup, 1=Visa, 2=Mastercard, 3=AE, 4=Discover', 'SCHEMA', 'dbo',
     'TABLE', 'tbl_ESIGNENROLLMENT', 'COLUMN', 'CreditType'
go

exec sp_addextendedproperty 'MS_Description', '-1=Not Used, 1=Sub, 2=Backup', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ESIGNENROLLMENT', 'COLUMN', 'SUBBACKUP'
go

create index _dta_index_tbl_ESIGNENROLLMENT_6_1192599537__K2_K58_K50_K52_K53_K54
    on tbl_ESIGNENROLLMENT (ICID, TYPE, DL, VYEAR, MAKE, MODEL)
    with (fillfactor = 90)
go

create index _dta_index_tbl_ESIGNENROLLMENT_6_1192599537__K30_K20_K19_K42_1
    on tbl_ESIGNENROLLMENT (DOB, ESIGNCOMPLETE, ESIGNID, SSN) include (ID)
    with (fillfactor = 90)
go

create index _dta_index_tbl_ESIGNENROLLMENT_6_1192599537__K5_K6
    on tbl_ESIGNENROLLMENT (STATUS, STATUS_NEW)
go

create index IX_tbl_ESIGNENROLLMENT_esignid_icid
    on tbl_ESIGNENROLLMENT (ESIGNID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_lname_ssn
    on tbl_ESIGNENROLLMENT (LNAME, SSN)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_idnum_incl_id_icid_cliid
    on tbl_ESIGNENROLLMENT (IDNUMBER) include (ID, ICID, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_clrstr_stat_cliid_esgncompl_incl1
    on tbl_ESIGNENROLLMENT (CLEARSTAR, STATUS, CLIENTID, ESIGNCOMPLETE) include (ID, STATUS_NEW, LID, SEX, ESIGNID,
                                                                                 CREATIONDATE, DOB, FNAME, MNAME, LNAME,
                                                                                 SSN, ADDRESS1, ADDRESS2, CITY, STATE,
                                                                                 ZIP)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_extusrid_incl1
    on tbl_ESIGNENROLLMENT (ExternalUserId) include (ID, ExternalEnrollmentId, ExternalEnrollmentDetails)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_extenrid
    on tbl_ESIGNENROLLMENT (ExternalEnrollmentId)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_extenrlmntdet
    on tbl_ESIGNENROLLMENT (ExternalEnrollmentDetails)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_cliid_incl1
    on tbl_ESIGNENROLLMENT (CLIENTID) include (ID, ICID, CREATIONDATE, DL, DLSTATE, VYEAR, MAKE, MODEL, MILES, IDNUMBER,
                                               GVW, TYPE)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_esgncmplt_dob_ssn_esgnid
    on tbl_ESIGNENROLLMENT (ESIGNCOMPLETE, DOB, SSN, ESIGNID)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_icid_lid_cliid_incl_id
    on tbl_ESIGNENROLLMENT (ICID, LID, CLIENTID) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_cliid_incl_id_icid_lid
    on tbl_ESIGNENROLLMENT (CLIENTID) include (ID, ICID, LID)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNENROLLMENT_lid_incl_id_icid_cliid
    on tbl_ESIGNENROLLMENT (LID) include (ID, ICID, CLIENTID)
    with (fillfactor = 90)
go

grant select on tbl_ESIGNENROLLMENT to cumulio_uat
go

create table tbl_ESIGNENROLLMENT_NOTES
(
    ID           int identity
        constraint PK_tbl_ESIGNENROLLMENT_NOTES
            primary key,
    EID          int                                                           not null
        constraint FK_tbl_ESIGNENROLLMENT_NOTES_tbl_ESIGNENROLLMENT
            references tbl_ESIGNENROLLMENT
            on update cascade on delete cascade,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNENROLLMENT_NOTES_CREATIONDATE default getdate() not null,
    NOTE         varchar(2000)                                                 not null
)
go

create index IX_tbl_ESIGNTERMINALLOCATIONS_cliid_act_custfld2
    on tbl_ESIGNTERMINALLOCATIONS (CLIENTID, ACTIVE, CUSTOMFIELD2)
    with (fillfactor = 90)
go

create index IX_ESIGNTERMINALLOCATIONS_active_custfld2_incl_loc
    on tbl_ESIGNTERMINALLOCATIONS (ACTIVE, CUSTOMFIELD2) include (LOCATION)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNTERMINALLOCATIONS_custfld2_incl_loc
    on tbl_ESIGNTERMINALLOCATIONS (CUSTOMFIELD2) include (LOCATION)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNTERMINALLOCATIONS_tid_active
    on tbl_ESIGNTERMINALLOCATIONS (TID, ACTIVE)
    with (fillfactor = 90)
go

create index IX_tbl_ESIGNTERMINALLOCATIONS_loc_id
    on tbl_ESIGNTERMINALLOCATIONS (LOCATION, ID)
    with (fillfactor = 90)
go

create table tbl_ESIGNUSERS
(
    ID             int identity
        constraint PK_tbl_ESIGNUSERS
            primary key,
    ACTIVE         int
        constraint DF_tbl_ESIGNUSERS_ACTIVE default 1               not null,
    TYPE           int                                              not null,
    CLIENTID       int                                              not null,
    LOGINCOUNT     int
        constraint DF_tbl_ESIGNUSERS_LOGINCOUNT default 0           not null,
    SEX            int                                              not null,
    CREATIONDATE   datetime
        constraint DF_tbl_ESIGNUSERS_CREATIONDATE default getdate() not null,
    LASTLOGIN      datetime
        constraint DF_tbl_ESIGNUSERS_LASTLOGIN default getdate()    not null,
    FNAME          varchar(100)                                     not null,
    LNAME          varchar(100)                                     not null,
    USERNAME       varchar(100)                                     not null,
    PASSWORD       varchar(100)                                     not null,
    PHONE          varchar(100),
    EMAIL          varchar(100),
    LOGIN_PASSWORD varchar(256)
)
go

create table tbl_ESIGNUSERLOCATIONS
(
    ID           int identity
        constraint PK_tbl_ESIGNUSERLOCATIONS
            primary key,
    UID          int                                                        not null
        constraint FK_tbl_ESIGNUSERLOCATIONS_tbl_ESIGNUSERS
            references tbl_ESIGNUSERS,
    LID          int                                                        not null
        constraint FK_tbl_ESIGNUSERLOCATIONS_tbl_ESIGNTERMINALLOCATIONS
            references tbl_ESIGNTERMINALLOCATIONS,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNUSERLOCATIONS_CREATIONDATE default getdate() not null
)
go

create table tbl_FEESCHEDULE
(
    ID       int identity
        constraint PK_tbl_FeeSchudule
            primary key
                with (fillfactor = 90),
    CLIENTID int not null,
    MINIMUM  money,
    MAXIMUM  money,
    AMT      money
)
go

create table tbl_FILENAMES
(
    ID       int identity
        constraint PK_tbl_FILENAMES
            primary key
                with (fillfactor = 90),
    CLIENTID int         not null,
    STATUS   int         not null,
    FILENAME varchar(50) not null
)
go

create table tbl_FSVLogging
(
    ID           int identity
        constraint PK_tbl_FSVLogging
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_FSVLogging_CREATIONDATE default getdate() not null,
    ICID         int                                                not null,
    TYPE         int                                                not null,
    FNAME        varchar(100)                                       not null,
    LNAME        varchar(100)                                       not null,
    FSVCustID    varchar(100),
    FSVCardID    varchar(100),
    RESPONSE     varchar(1000),
    REQUEST      varchar(1000),
    LASTMODIFIED datetime
)
go

exec sp_addextendedproperty 'MS_Description', '1=3092 Create Card, 2=Activation, 3=Settle Card', 'SCHEMA', 'dbo',
     'TABLE', 'tbl_FSVLogging', 'COLUMN', 'TYPE'
go

create table tbl_FSVTest
(
    ID           int identity
        constraint PK_tbl_FSVTest
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_FSVTest_CREATIONDATE default getdate() not null,
    REQUEST      varchar(50)                                     not null,
    RESPONSE     varchar(50)
)
go

create table tbl_ICNOTES
(
    ID           int identity
        constraint PK_tbl_ICNOTES
            primary key,
    UID          int                                             not null,
    CLIENTID     int                                             not null,
    ICID         int                                             not null,
    ALERT        int
        constraint DF_tbl_ICNOTES_ALERT default 0                not null,
    CREATIONDATE datetime
        constraint DF_tbl_ICNOTES_CREATIONDATE default getdate() not null,
    ALERTSENT    datetime,
    NOTES        varchar(8000)                                   not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Not Required, 1=Pending, 2=Sent', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ICNOTES', 'COLUMN', 'ALERT'
go

create index IX_tbl_ICID_INCL_ID
    on tbl_ICNOTES (ICID) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ICNOTES_icid_inlc1
    on tbl_ICNOTES (ICID) include (ID, UID, CREATIONDATE, NOTES)
    with (fillfactor = 90)
go

create table tbl_ICS
(
    ID                          int identity,
    CLIENTID                    int                                 not null
        constraint FK_tbl_ICS_tbl_CLIENTS
            references tbl_CLIENTS
            on update cascade on delete cascade,
    SID                         int                                 not null,
    EC1099                      int
        constraint DF_tbl_ICS_EC1099 default 0                      not null,
    EQXID                       int
        constraint DF_tbl_ICS_EQXID default 0                       not null,
    EQXCORE                     int
        constraint DF_tbl_ICS_EQXTAX1 default 0                     not null,
    EQXTAX                      int
        constraint DF_tbl_ICS_EQXTAX default 0                      not null,
    INTEGRITY                   int
        constraint DF_tbl_ICS_INTEGRITY default 0                   not null,
    TCC                         int
        constraint DF_tbl_ICS_TCC default 0                         not null,
    CHECKQUE                    int
        constraint DF_tbl_ICS_CHECKQUE default 0                    not null,
    ALERTTEST                   int
        constraint DF_tbl_ICS_ALERTTEST default 0                   not null,
    AUTOTERM                    int
        constraint DF_tbl_ICS_AUTOTERM_1 default 0                  not null,
    UID                         int                                 not null,
    SS4                         int                                 not null,
    CHP                         int                                 not null,
    AZ                          int                                 not null,
    ONMONEYNETWORK              int
        constraint DF_tbl_ICS_ONMONEYNETWORK_1 default 0            not null,
    MONEYNETWORKSENT            int
        constraint DF_tbl_ICS_MONEYNETWORKSENT_1 default 0          not null,
    MONEYNETWORKSENTDATE        datetime,
    CONTDATE                    datetime                            not null,
    SUSPERM                     int
        constraint DF_tbl_ICS_SUSPERM default 0                     not null,
    AUDIT                       int
        constraint DF_tbl_ICS_AUDIT default 0                       not null,
    ROLLUPID                    int                                 not null,
    SUSPEND                     int
        constraint DF_tbl_ICS_SUSPEND default 0                     not null,
    PASS                        int
        constraint DF_tbl_ICS_PASS default 0                        not null,
    ICSTATUS                    int
        constraint DF_tbl_ICS_ICSTATUS default 1                    not null,
    ICSTATUS_MEMORY             int
        constraint DF_tbl_ICS_ICSTATUS_MEMORY default 0             not null,
    PROFILESTATUS               int
        constraint DF_tbl_ICS_PROFILESTATUS default 0               not null,
    ENROLLMENTINSTRUCTIONSTATUS int
        constraint DF_tbl_ICS_ENROLLMENTINSTRUCTIONSTATUS default 0 not null,
    CREATIONDATE                datetime
        constraint DF_tbl_ICS_CREATIONDATE default getdate()        not null,
    MODIFYDATE                  datetime
        constraint DF_tbl_ICS_MODIFYDATE default getdate()          not null,
    ONTC                        int
        constraint DF_tbl_ICS_ONTC_1 default 0                      not null,
    ONBlue                      int
        constraint DF_tbl_ICS_ONTC1 default 0                       not null,
    DIRECTDEPOSIT               int                                 not null,
    INSCARDPRINTED              int                                 not null,
    INSCARDREADY                int
        constraint DF_tbl_ICS_INSCARDREADY_1 default 0              not null,
    ICAGREEMENT                 int                                 not null,
    W9FILE                      int                                 not null,
    OccAccPolicyInEffect        int                                 not null,
    ChargeAFee                  int                                 not null,
    ChargedFee                  int                                 not null,
    IDBusType                   int                                 not null,
    ICTypeID                    int                                 not null,
    DDTYPE                      int
        constraint DF_tbl_ICS_DDTYPE default 0                      not null,
    NEWHIREREADY                int
        constraint DF_tbl_ICS_NEWHIREREADY default 1                not null,
    NEWHIREDONE                 int
        constraint DF_tbl_ICS_NEWHIREDONE default 0                 not null,
    tGUID                       uniqueidentifier
        constraint DF_tbl_ICS_tGUID default newid()                 not null,
    DOB                         datetime,
    TERMDATE                    datetime,
    TERMDELAY                   datetime,
    TCAccount                   varchar(50),
    BlueCustID                  varchar(50),
    BlueCardID                  varchar(50),
    ClientSpecificID            varchar(50),
    FNAME                       varchar(50),
    MNAME                       varchar(50),
    LNAME                       varchar(50)                         not null,
    ADDR1                       varchar(50)                         not null,
    ADDR2                       varchar(50),
    CITY                        varchar(50),
    STATE                       varchar(50),
    BASEDSTATE                  varchar(50),
    ZIP                         varchar(50),
    SSN                         varchar(100),
    TAXID                       varchar(50),
    CONTACT                     varchar(100),
    phHOME                      varchar(50),
    phWORK                      varchar(50),
    phWORKEXT                   varchar(50),
    phMOBILE                    varchar(50),
    phPAGER                     varchar(50),
    ACCTNUM                     varchar(50),
    ROUTINGNUM                  varchar(50),
    OCCAccCompany               varchar(100),
    OCCAccPolicyNum             varchar(100),
    WorkersCompCompany          varchar(100),
    WorkersCompPolicyNum        datetime,
    AutoInsuranceCompany        varchar(100),
    AutoInsurancePolicyNum      varchar(100),
    VINS                        varchar(1000),
    Notes                       varchar(1000),
    Email                       varchar(100),
    IssuingState                varchar(100),
    License                     varchar(100),
    ExpirationDate              datetime,
    UNIQUETAG                   varchar(20),
    LASTEID                     int,
    DDCountry                   varchar(50),
    home_client_id              bigint,
    contractor_guid             uniqueidentifier,
    auto_master_sent            int
        constraint df_tbl_ics_auto_master_sent default 0            not null,
    insured_id                  uniqueidentifier,
    partnerContractorId         uniqueidentifier
        constraint df_tbl_ics_partnerContractorId default newid()   not null,
    constraint PK_tbl_ICS
        primary key (ID, CLIENTID, SID),
    constraint UC_tbl_ICS_CLIENTID_SID
        unique (CLIENTID, SID)
)
go

exec sp_addextendedproperty 'MS_Description', '0=Paper, 1=Electronic', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN',
     'EC1099'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN', 'EQXCORE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN', 'EQXTAX'
go

exec sp_addextendedproperty 'MS_Description', '0=Off, 1=On', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN', 'INTEGRITY'
go

exec sp_addextendedproperty 'MS_Description', '0=Off, 1=On', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN', 'TCC'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN',
     'ONMONEYNETWORK'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN',
     'MONEYNETWORKSENT'
go

exec sp_addextendedproperty 'MS_Description', 'NONE = 0, PREREGISTERMINIMAL = 1, PREREGISTERFULL = 2, COMPLETED = 3',
     'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN', 'PROFILESTATUS'
go

exec sp_addextendedproperty 'MS_Description', 'NONE = 0, PENDING = 1, SENT = 2', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS',
     'COLUMN', 'ENROLLMENTINSTRUCTIONSTATUS'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Sent', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN',
     'ONTC'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Sent', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN',
     'ONBlue'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS', 'COLUMN',
     'INSCARDREADY'
go

exec sp_addextendedproperty 'MS_Description', '0=Nothing, 1=Checking, 2=Savings', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS',
     'COLUMN', 'DDTYPE'
go

create index IX_tbl_ICS_CLIENTID
    on tbl_ICS (CLIENTID)
go

create index IX_tbl_ICS_ID
    on tbl_ICS (ID)
go

create index IX_tbl_ICS_tGUID
    on tbl_ICS (tGUID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_ClientSpecificID
    on tbl_ICS (ClientSpecificID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_ICSTATUS
    on tbl_ICS (ICSTATUS)
go

create index IX_tbl_ICS_ROLLUPID
    on tbl_ICS (ROLLUPID)
go

create index _dta_index_tbl_ICS_6_1055796431__K63_K56_K47
    on tbl_ICS (SSN, LNAME, DOB)
    with (fillfactor = 90)
go

create index _dta_index_tbl_ICS_6_1055796431__K53_K2_1
    on tbl_ICS (ClientSpecificID, CLIENTID) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ics_clientid_termdate
    on tbl_ICS (CLIENTID, TERMDATE)
    with (fillfactor = 90)
go

create index idx_tbl_ICS_contractor_guid
    on tbl_ICS (contractor_guid)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_icstat_incl1
    on tbl_ICS (CLIENTID, ICSTATUS) include (ID, SID, CONTDATE, ROLLUPID, CREATIONDATE, DIRECTDEPOSIT, ICTypeID, DOB,
                                             TERMDATE, ClientSpecificID, FNAME, LNAME, ADDR1, ADDR2, CITY, STATE, ZIP,
                                             SSN, WorkersCompCompany, WorkersCompPolicyNum, ACCTNUM, ROUTINGNUM,
                                             LASTEID, home_client_id)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_dob
    on tbl_ICS (DOB)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_chgafee_chgdfee
    on tbl_ICS (CLIENTID, ChargeAFee, ChargedFee)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_dds_acctnum_routnum
    on tbl_ICS (DIRECTDEPOSIT, ACCTNUM, ROUTINGNUM)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_contdt_termdt_incl_cliid
    on tbl_ICS (CONTDATE, TERMDATE) include (CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_lnam_ssn_incl1
    on tbl_ICS (LNAME, SSN) include (ID, CLIENTID, SID, ROLLUPID, TERMDATE, FNAME)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_sid_cliid_icstat
    on tbl_ICS (SID, CLIENTID, ICSTATUS)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_cntrctrguid
    on tbl_ICS (CLIENTID, contractor_guid) include (ID, SSN, SID, CONTDATE, ICSTATUS, MODIFYDATE, DOB, TERMDATE,
                                                    TERMDELAY, ClientSpecificID, FNAME, MNAME, LNAME, ADDR1, ADDR2,
                                                    CITY, STATE, ZIP, TAXID, Email, DDCountry)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_profstat_inclid
    on tbl_ICS (PROFILESTATUS) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_icstat_incl1
    on tbl_ICS (ICSTATUS) include (ID, CLIENTID, TERMDATE, FNAME, LNAME)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_incl1
    on tbl_ICS (CLIENTID) include (ID, SID, AUDIT, ROLLUPID, SUSPEND, PASS, CREATIONDATE, ChargeAFee, ChargedFee,
                                   ICTypeID, NEWHIREREADY, DOB, TERMDATE, TERMDELAY, ClientSpecificID, FNAME, LNAME)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_susperm_incl_id
    on tbl_ICS (SUSPERM) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_icstat_crdt_incl1
    on tbl_ICS (ICSTATUS, CREATIONDATE) include (ID, CLIENTID, ROLLUPID, PROFILESTATUS, DOB, FNAME, MNAME, LNAME, ADDR1,
                                                 ADDR2, CITY, STATE, ZIP, SSN, phHOME, phMOBILE)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_crdt_ssn_incl1
    on tbl_ICS (CREATIONDATE, SSN) include (ID, CLIENTID, ROLLUPID, ICSTATUS, PROFILESTATUS, DOB, FNAME, MNAME, LNAME,
                                            ADDR1, ADDR2, CITY, STATE, ZIP, phHOME, phMOBILE, Email)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_lstid_incl1
    on tbl_ICS (LASTEID) include (ID, CLIENTID, SID, ROLLUPID, ICSTATUS, DIRECTDEPOSIT, FNAME, LNAME, ACCTNUM,
                                  ROUTINGNUM, WorkersCompCompany, WorkersCompPolicyNum, home_client_id, contractor_guid)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_dd_incl1
    on tbl_ICS (DIRECTDEPOSIT) include (ID, CLIENTID, SID, tGUID, ACCTNUM, ROUTINGNUM, BlueCustID, BlueCardID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_enrinststat_icstat_incl1
    on tbl_ICS (ENROLLMENTINSTRUCTIONSTATUS, ICSTATUS) include (ID, CLIENTID, FNAME, LNAME, Email)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_contdt_incl_1
    on tbl_ICS (CONTDATE) include (CLIENTID, ID, ROLLUPID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_icstatus_incl1
    on tbl_ICS (ICSTATUS) include (ID, CLIENTID, SID, ROLLUPID, TERMDATE, TERMDELAY, ClientSpecificID, FNAME, LNAME)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_blcstid
    on tbl_ICS (BlueCustID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_dd_incl2
    on tbl_ICS (DIRECTDEPOSIT) include (ID, CLIENTID, SID, tGUID, BlueCustID, BlueCardID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_dd_incl3
    on tbl_ICS (DIRECTDEPOSIT) include (ID, CLIENTID, SID, tGUID, ACCTNUM, ROUTINGNUM)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_rllpid_incl_1
    on tbl_ICS (ROLLUPID) include (ID, CLIENTID, SSN)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_eqxid
    on tbl_ICS (EQXID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_contguid_incl1
    on tbl_ICS (contractor_guid) include (ID, CLIENTID, FNAME, LNAME, SSN)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_contguid_cover2
    on tbl_ICS (CLIENTID, contractor_guid) include (ID, SID, CONTDATE, ROLLUPID, ICSTATUS, MODIFYDATE, DOB, TERMDATE,
                                                    TERMDELAY, ClientSpecificID, FNAME, MNAME, LNAME, ADDR1, ADDR2,
                                                    CITY, STATE, ZIP, SSN, TAXID, Email, DDCountry, insured_id)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_zip_contguid_incl1
    on tbl_ICS (ZIP, contractor_guid) include (ID, CLIENTID, ROLLUPID, ICSTATUS, FNAME, LNAME, ADDR1, ADDR2, CITY,
                                               STATE, phHOME, phWORK, phMOBILE, phPAGER, Email)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_icstat_incl2
    on tbl_ICS (CLIENTID, ICSTATUS) include (ID, SID, ROLLUPID, DIRECTDEPOSIT, FNAME, LNAME, ACCTNUM, ROUTINGNUM,
                                             WorkersCompCompany, WorkersCompPolicyNum, LASTEID, home_client_id,
                                             contractor_guid)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_contdt_incl1
    on tbl_ICS (CLIENTID, CONTDATE) include (ID, SID, ROLLUPID, ICSTATUS, DIRECTDEPOSIT, FNAME, LNAME, ACCTNUM,
                                             ROUTINGNUM, WorkersCompCompany, WorkersCompPolicyNum, LASTEID,
                                             home_client_id)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_insdid_id
    on tbl_ICS (CLIENTID, insured_id, ID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_trmdt_incl_1
    on tbl_ICS (CLIENTID, TERMDATE) include (ID, SID, FNAME, LNAME)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_incl2
    on tbl_ICS (CLIENTID) include (SID, ROLLUPID, CREATIONDATE, TERMDATE, FNAME, MNAME, LNAME, SSN, Email,
                                   contractor_guid)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_ssn_icstat_crdt
    on tbl_ICS (CLIENTID, SSN, ICSTATUS, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_trmdt_incl_2
    on tbl_ICS (CLIENTID, TERMDATE) include (ID, ROLLUPID, contractor_guid)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_contdt_incl_2
    on tbl_ICS (CLIENTID, CONTDATE) include (ID, SID, ROLLUPID, ICSTATUS, DIRECTDEPOSIT, ClientSpecificID, FNAME, LNAME,
                                             ACCTNUM, ROUTINGNUM, WorkersCompCompany, WorkersCompPolicyNum, LASTEID,
                                             home_client_id)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_trmdt_insdid_cover_1
    on tbl_ICS (CLIENTID, TERMDATE, insured_id) include (ID, SID, EC1099, EQXID, EQXCORE, EQXTAX, INTEGRITY, TCC,
                                                         CHECKQUE, ALERTTEST, AUTOTERM, UID, SS4, CHP, AZ,
                                                         ONMONEYNETWORK, MONEYNETWORKSENT, MONEYNETWORKSENTDATE,
                                                         CONTDATE, SUSPERM, AUDIT, ROLLUPID, SUSPEND, PASS, ICSTATUS,
                                                         ICSTATUS_MEMORY, PROFILESTATUS, ENROLLMENTINSTRUCTIONSTATUS,
                                                         CREATIONDATE, MODIFYDATE, ONTC, ONBlue, DIRECTDEPOSIT,
                                                         INSCARDPRINTED, INSCARDREADY, ICAGREEMENT, W9FILE,
                                                         OccAccPolicyInEffect, ChargeAFee, ChargedFee, IDBusType,
                                                         ICTypeID, DDTYPE, NEWHIREREADY, NEWHIREDONE, tGUID, DOB,
                                                         TERMDELAY, TCAccount, BlueCustID, BlueCardID, ClientSpecificID,
                                                         FNAME, MNAME, LNAME, ADDR1, ADDR2, CITY, STATE, BASEDSTATE,
                                                         ZIP, SSN, TAXID, CONTACT, phHOME, phWORK, phWORKEXT, phMOBILE,
                                                         phPAGER, ACCTNUM, ROUTINGNUM, OCCAccCompany, OCCAccPolicyNum,
                                                         WorkersCompCompany, WorkersCompPolicyNum, AutoInsuranceCompany,
                                                         AutoInsurancePolicyNum, VINS, Notes, Email, IssuingState,
                                                         License, ExpirationDate, UNIQUETAG, LASTEID, DDCountry,
                                                         home_client_id, contractor_guid, auto_master_sent,
                                                         partnerContractorId)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_cntdt_icstat_cntrguid_incl1
    on tbl_ICS (CLIENTID, CONTDATE, ICSTATUS, contractor_guid) include (ID, SID, ROLLUPID, DIRECTDEPOSIT, FNAME, LNAME,
                                                                        ACCTNUM, ROUTINGNUM, WorkersCompCompany,
                                                                        WorkersCompPolicyNum, home_client_id)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_cliid_autmstsnt_incl_id
    on tbl_ICS (CLIENTID, auto_master_sent) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ICS
    on tbl_ICS (CLIENTID, contractor_guid) include (ID, SID, ROLLUPID, ICSTATUS, DIRECTDEPOSIT, FNAME, LNAME, ACCTNUM,
                                                    ROUTINGNUM, WorkersCompCompany, WorkersCompPolicyNum,
                                                    home_client_id)
    with (fillfactor = 90)
go

create index IX_tbl_ICS_ins_id_incl_id_cliid_trmdt_cntrguid
    on tbl_ICS (insured_id) include (ID, CLIENTID, TERMDATE, contractor_guid)
    with (fillfactor = 90)
go

 
 
 
 
CREATE TRIGGER [dbo].[tbl_ICS_AfterInsert] ON [dbo].[tbl_ICS]
AFTER INSERT AS
BEGIN
declare @CONTRACTOR_GUID as uniqueidentifier;
 
SET NOCOUNT ON;
 
IF EXISTS(SELECT * FROM inserted)
BEGIN
-- using insert set to cover edge case of multi-record insert
-- resulting in potentially > 1 record in inserted table
--ENG-2374 STUFF
declare @SSN varchar(100) = (select dbo.decrypt3DES2K(SSN, 'aa5d08ea830a3df0e61f951b207f6a7aefece4fc') from inserted)
set @SSN = left(@SSN,3) + '-' + substring(@SSN, 4, 2) + '-' + right(@SSN, 4)
 
declare @LNAME varchar(50) = (select LNAME from inserted)
declare @DOB DATETIME = (select DOB from inserted)
declare @CLIENTID INT = (select clientid from inserted)
 
 
declare @lastone int = (select max(id) from tbl_ESIGNENROLLMENT (nolock) where DOB = @DOB and LNAME = @LNAME and SSN = @SSN)
declare @enrollment_id uniqueidentifier = (select ExternalEnrollmentId from tbl_ESIGNENROLLMENT (nolock) where id = @lastone and CLIENTID = @CLIENTID)
 
insert into [dbo].[contractor_guid_create_queue] (ic_id, enrollment_id )
select id, @enrollment_id from inserted where contractor_guid is NULL
AND DOB IS NOT NULL AND COALESCE(SSN, '') <> '' AND COALESCE(LNAME,'') <> ''
--ENG-2374 STUFF
 
INSERT INTO tbl_ICS_HISTORY
(
MODDATE,
ACCTNUM, ADDR1, ADDR2, ALERTTEST, AUDIT, AutoInsuranceCompany,
AutoInsurancePolicyNum, AUTOTERM, AZ, BASEDSTATE, BlueCardID,
BlueCustID, ChargeAFee, ChargedFee, CHECKQUE, CHP, CITY, CLIENTID,
ClientSpecificID, CONTACT, CONTDATE, contractor_guid, CREATIONDATE,
DDCountry, DDTYPE, DIRECTDEPOSIT, DOB, EC1099, Email,
ENROLLMENTINSTRUCTIONSTATUS, EQXCORE, EQXID, EQXTAX, ExpirationDate,
FNAME, home_client_id, ICAGREEMENT, ICSTATUS, ICSTATUS_MEMORY,
ICTypeID, ID, IDBusType, INSCARDPRINTED, INSCARDREADY, INTEGRITY,
IssuingState, LASTEID, License, LNAME, MNAME, MODIFYDATE,
MONEYNETWORKSENT, MONEYNETWORKSENTDATE, NEWHIREDONE, NEWHIREREADY,
Notes, OCCAccCompany, OccAccPolicyInEffect, OCCAccPolicyNum, ONBlue,
ONMONEYNETWORK, ONTC, PASS, phHOME, phMOBILE, phPAGER, phWORK, phWORKEXT,
PROFILESTATUS, ROLLUPID, ROUTINGNUM, SID, SS4, SSN, STATE, SUSPEND, SUSPERM,
TAXID, TCAccount, TCC, TERMDATE, TERMDELAY, tGUID, UID, UNIQUETAG, VINS,
W9FILE, WorkersCompCompany, WorkersCompPolicyNum, ZIP
)
SELECT
GETDATE(),
ACCTNUM, ADDR1, ADDR2, ALERTTEST, AUDIT, AutoInsuranceCompany,
AutoInsurancePolicyNum, AUTOTERM, AZ, BASEDSTATE, BlueCardID,
BlueCustID, ChargeAFee, ChargedFee, CHECKQUE, CHP, CITY, CLIENTID,
ClientSpecificID, CONTACT, CONTDATE, contractor_guid, CREATIONDATE,
DDCountry, DDTYPE, DIRECTDEPOSIT, DOB, EC1099, Email,
ENROLLMENTINSTRUCTIONSTATUS, EQXCORE, EQXID, EQXTAX, ExpirationDate,
FNAME, home_client_id, ICAGREEMENT, ICSTATUS, ICSTATUS_MEMORY,
ICTypeID, ID, IDBusType, INSCARDPRINTED, INSCARDREADY, INTEGRITY,
IssuingState, LASTEID, License, LNAME, MNAME, MODIFYDATE,
MONEYNETWORKSENT, MONEYNETWORKSENTDATE, NEWHIREDONE, NEWHIREREADY,
Notes, OCCAccCompany, OccAccPolicyInEffect, OCCAccPolicyNum, ONBlue,
ONMONEYNETWORK, ONTC, PASS, phHOME, phMOBILE, phPAGER, phWORK, phWORKEXT,
PROFILESTATUS, ROLLUPID, ROUTINGNUM, SID, SS4, SSN, STATE, SUSPEND, SUSPERM,
TAXID, TCAccount, TCC, TERMDATE, TERMDELAY, tGUID, UID, UNIQUETAG, VINS,
W9FILE, WorkersCompCompany, WorkersCompPolicyNum, ZIP
FROM
inserted
END
 
END
go

CREATE trigger [dbo].[tbl_ICS_AfterUpdate] on [dbo].[tbl_ICS]
after update
as
begin
    IF (@@ROWCOUNT = 0)
    RETURN;
       
    SET NOCOUNT ON;
       
    if  exists(select * from inserted) and exists(select * from deleted)
    begin
        INSERT INTO tbl_ICS_HISTORY
            (
            MODDATE,
            ACCTNUM, ADDR1, ADDR2, ALERTTEST, AUDIT, AutoInsuranceCompany,
            AutoInsurancePolicyNum, AUTOTERM, AZ, BASEDSTATE, BlueCardID,
            BlueCustID, ChargeAFee, ChargedFee, CHECKQUE, CHP, CITY, CLIENTID,
            ClientSpecificID, CONTACT, CONTDATE, contractor_guid, CREATIONDATE,
            DDCountry, DDTYPE, DIRECTDEPOSIT, DOB, EC1099, Email,
            ENROLLMENTINSTRUCTIONSTATUS, EQXCORE, EQXID, EQXTAX, ExpirationDate,
            FNAME, home_client_id, ICAGREEMENT, ICSTATUS, ICSTATUS_MEMORY,
            ICTypeID, ID, IDBusType, INSCARDPRINTED, INSCARDREADY, INTEGRITY,
            IssuingState, LASTEID, License, LNAME, MNAME, MODIFYDATE,
            MONEYNETWORKSENT, MONEYNETWORKSENTDATE, NEWHIREDONE, NEWHIREREADY,
            Notes, OCCAccCompany, OccAccPolicyInEffect, OCCAccPolicyNum, ONBlue,
            ONMONEYNETWORK, ONTC, PASS, phHOME, phMOBILE, phPAGER, phWORK, phWORKEXT,
            PROFILESTATUS, ROLLUPID, ROUTINGNUM, SID, SS4, SSN, STATE, SUSPEND, SUSPERM,
            TAXID, TCAccount, TCC, TERMDATE, TERMDELAY, tGUID, UID, UNIQUETAG, VINS,
            W9FILE, WorkersCompCompany, WorkersCompPolicyNum, ZIP
            )
        SELECT
            GETDATE(),
            ACCTNUM, ADDR1, ADDR2, ALERTTEST, AUDIT, AutoInsuranceCompany,
            AutoInsurancePolicyNum, AUTOTERM, AZ, BASEDSTATE, BlueCardID,
            BlueCustID, ChargeAFee, ChargedFee, CHECKQUE, CHP, CITY, CLIENTID,
            ClientSpecificID, CONTACT, CONTDATE, contractor_guid, CREATIONDATE,
            DDCountry, DDTYPE, DIRECTDEPOSIT, DOB, EC1099, Email,
            ENROLLMENTINSTRUCTIONSTATUS, EQXCORE, EQXID, EQXTAX, ExpirationDate,
            FNAME, home_client_id, ICAGREEMENT, ICSTATUS, ICSTATUS_MEMORY,
            ICTypeID, ID, IDBusType, INSCARDPRINTED, INSCARDREADY, INTEGRITY,
            IssuingState, LASTEID, License, LNAME, MNAME, MODIFYDATE,
            MONEYNETWORKSENT, MONEYNETWORKSENTDATE, NEWHIREDONE, NEWHIREREADY,
            Notes, OCCAccCompany, OccAccPolicyInEffect, OCCAccPolicyNum, ONBlue,
            ONMONEYNETWORK, ONTC, PASS, phHOME, phMOBILE, phPAGER, phWORK, phWORKEXT,
            PROFILESTATUS, ROLLUPID, ROUTINGNUM, SID, SS4, SSN, STATE, SUSPEND, SUSPERM,
            TAXID, TCAccount, TCC, TERMDATE, TERMDELAY, tGUID, UID, UNIQUETAG, VINS,
            W9FILE, WorkersCompCompany, WorkersCompPolicyNum, ZIP
        FROM
            inserted
  
        if update(lname) OR update(DOB) or update(SSN)
        -- note that update() is true even if the value of the field itself did NOT change
        begin
            -- using coalesce to handle NULL comparisons on strings.
            -- also forc datetime type to string and the use coalesce to handle NULL comparisons
            insert into [dbo].[contractor_guid_update_queue] (ic_id )
            select i.ID --, i.lname, i.dob, i.ssn
            from inserted i
                inner join deleted d on (i.ID = d.ID)
            where
                (   -- verify an actual change of value has occured.
                    coalesce(i.lname,'') <> coalesce(d.lname,'')
                    OR
                    coalesce(CONVERT(VARCHAR(10),i.DOB,112),'') <> coalesce(CONVERT(VARCHAR(10),d.DOB,112),'')
                    OR
                    coalesce(i.SSN,'') <> coalesce(d.SSN,'')
                )
                AND
                (   -- enforce rule that all three of these special "quad" fields must be not null
                    (i.lname is NOT NULL and len(i.lname) > 0) -- lname must be at least 1 character, Ryder test accounts are 1 char
                    AND
                    i.DOB is NOT NULL
                    AND
                    i.SSN is NOT NULL
                )
        end
    end
end


go

 
CREATE TRIGGER tbl_ICS_Home_Client_Audit ON tbl_ICS
AFTER INSERT, UPDATE AS
BEGIN
    -- Created:  2016-02-29 By Timmus
    -- Modified: 2016-02-29 By Timmus
    -- Purpose:  record changes to home_client_id
    IF @@ROWCOUNT = 0 -- abort if the trigger was fired without any changes
        RETURN
 
    SET NOCOUNT ON -- do not return anything to the caller
 
    IF EXISTS(SELECT * FROM inserted) AND EXISTS(SELECT * FROM deleted)
        BEGIN -- UPDATE
            IF NOT UPDATE(home_client_id)
                RETURN
 
            -- I am using -1 as I do not believe the IC table has a current modified_by concept
            INSERT INTO
                ic_home_client_audit (
                    ic_id, modified_by, modified_on, type, old_value, new_value
                )
                SELECT
                    i.ID, -1, GETDATE(), 'update', d.home_client_id, i.home_client_id
                FROM
                    inserted i
                    INNER JOIN deleted d ON d.ID = i.ID
                WHERE
                    COALESCE(d.home_client_id, 0) <> COALESCE(i.home_client_id, 0)
        END
    ELSE
        BEGIN
            IF EXISTS(SELECT * FROM inserted) AND NOT EXISTS(SELECT * FROM deleted)
                BEGIN -- INSERT
                    -- I am using -1 as I do not believe the IC table has a current modified_by concept
                    INSERT INTO
                        ic_home_client_audit (
                            ic_id, modified_by, modified_on, type, old_value, new_value
                        )
                        SELECT
                            i.ID, -1, GETDATE(), 'insert', NULL, i.home_client_id
                        FROM
                            inserted i
                END
        END
END
go


CREATE TRIGGER tbl_ICS_Home_Client_Cascade ON tbl_ICS
AFTER UPDATE AS
BEGIN
    -- Created  2016-02-29 By Timmus
    -- Modified 2016-02-29 By Timmus
    -- Purpose  all the ICs that belong to a group of clients must have their home_client_id synchronized
 
    IF @@ROWCOUNT = 0 -- abort if the trigger was fired without any changes
        RETURN
 
    SET NOCOUNT ON -- do not return anything to the caller
 
    IF NOT EXISTS(SELECT * FROM inserted) OR NOT EXISTS(SELECT * FROM deleted) -- abort if the trigger was fired without any updates
        RETURN
 
    IF NOT UPDATE(home_client_id)
        RETURN
 
    -- update sibling ICs
    UPDATE
        S
    SET
        S.home_client_id = I.home_client_id
    FROM
        tbl_ICS S
        INNER JOIN inserted I ON I.ClientSpecificID = S.ClientSpecificID AND I.ID <> S.ID
    WHERE
        S.home_client_id <> I.home_client_id AND
        S.CLIENTID IN (
            SELECT
                client_id
            FROM
                group_members G1
            WHERE
                G1.client_id <> I.CLIENTID AND
                G1.group_id IN (
                    SELECT
                        group_id
                    FROM
                        group_members G2
                        INNER JOIN groups G ON G.id = G2.group_id AND G.type = 'Crossover Upcharges'
                    WHERE
                        G2.client_id = I.CLIENTID
                )
        )
END
go

 
 
CREATE trigger [dbo].[tbl_ICS_InsuranceQueue] on [dbo].[tbl_ICS]
    after update
    as
    begin
        IF (@@ROWCOUNT = 0)
            RETURN;
 
        SET NOCOUNT ON;
 
        if exists(select * from inserted) and exists(select * from deleted)
            begin
                if update(termdate)
                    begin
                        insert into InsuranceDeductionQueue(Status, DeductionId, StmClientId, TriggeredBy, ContractorId,
                                                            InsuredId)
                        select case when i.termdate is null then 'active' else 'inactive' end,
                               icd.id,
                               i.clientid,
                               case when i.termdate is null then 'ICActivated' else 'ICTerminated' end,
                               i.contractor_guid,
                               i.insured_id
                        from inserted i (nolock)
                                 inner join tbl_ic_deductions icd (nolock) on i.id = icd.icid
                                 inner join tbl_client_deductions cd (nolock) on cd.id = icd.clientdeductionid
                                 inner join tbl_master_deductions md (nolock) on md.id = cd.masterdeductionid
                                 inner join tbl_categories c (nolock) on c.id = md.categoryid
                        where i.insured_id is not null
                          and c.IS_IC_INSURE_CATEGORY = 1
                          and icd.id not in (select DeductionId
                                             from InsuranceDeductionQueue (nolock)
                                             where InsertedDate >= dateadd(ss, -2, getdate())
                                             group by DeductionId)
                        group by i.termdate, icd.id, i.CLIENTID, i.contractor_guid, i.insured_id
                    end
            end
    end

go

grant select on tbl_ICS to cumulio_uat
go

grant delete, insert, update on tbl_ICS to svc_dedcoord_uat
go

create table tbl_ICS_HISTORY
(
    IDID                        int identity
        constraint PK_tbl_ICS_HISTORY
            primary key
                with (fillfactor = 80),
    MODDATE                     datetime
        constraint DF_tbl_ICS_HISTORY_MODDATE default getdate()    not null,
    ID                          int                                not null,
    CLIENTID                    int                                not null,
    SID                         int                                not null,
    EC1099                      int
        constraint DF_tbl_ICS_HISTORY_EC1099 default 0             not null,
    EQXID                       int                                not null,
    CHECKQUE                    int                                not null,
    UID                         int                                not null,
    SS4                         int                                not null,
    CHP                         int                                not null,
    AZ                          int                                not null,
    ONMONEYNETWORK              int
        constraint DF_tbl_ICS_HISTORY_ONMONEYNETWORK_1 default 0   not null,
    MONEYNETWORKSENT            int
        constraint DF_tbl_ICS_HISTORY_MONEYNETWORKSENT_1 default 0 not null,
    MONEYNETWORKSENTDATE        datetime,
    CONTDATE                    datetime                           not null,
    SUSPERM                     int
        constraint DF_tbl_ICS_HISTORY_SUSPERM default 0            not null,
    AUDIT                       int                                not null,
    ROLLUPID                    int                                not null,
    SUSPEND                     int                                not null,
    PASS                        int                                not null,
    CREATIONDATE                datetime                           not null,
    MODIFYDATE                  datetime                           not null,
    ONTC                        int
        constraint DF_tbl_ICS_HISTORY_ONTC default 0               not null,
    DIRECTDEPOSIT               int                                not null,
    INSCARDPRINTED              int                                not null,
    INSCARDREADY                int                                not null,
    ICAGREEMENT                 int                                not null,
    W9FILE                      int                                not null,
    OccAccPolicyInEffect        int                                not null,
    ChargeAFee                  int                                not null,
    ChargedFee                  int                                not null,
    IDBusType                   int                                not null,
    ICTypeID                    int                                not null,
    DDTYPE                      int
        constraint DF_tbl_ICS_HISTORY_DDTYPE default 0             not null,
    NEWHIREREADY                int
        constraint DF_tbl_ICS_HISTORY_NEWHIREREADY default 1       not null,
    NEWHIREDONE                 int
        constraint DF_tbl_ICS_HISTORY_NEWHIREDONE default 0        not null,
    DOB                         datetime,
    TERMDATE                    datetime,
    TERMDELAY                   datetime,
    TCAccount                   varchar(50),
    ClientSpecificID            varchar(50),
    FNAME                       varchar(50),
    MNAME                       varchar(50),
    LNAME                       varchar(50)                        not null,
    ADDR1                       varchar(50)                        not null,
    ADDR2                       varchar(50),
    CITY                        varchar(50),
    STATE                       varchar(50),
    BASEDSTATE                  varchar(50),
    ZIP                         varchar(50),
    SSN                         varchar(100),
    TAXID                       varchar(50),
    CONTACT                     varchar(100),
    phHOME                      varchar(50),
    phWORK                      varchar(50),
    phWORKEXT                   varchar(50),
    phMOBILE                    varchar(50),
    phPAGER                     varchar(50),
    ACCTNUM                     varchar(50),
    ROUTINGNUM                  varchar(50),
    OCCAccCompany               varchar(100),
    OCCAccPolicyNum             varchar(100),
    WorkersCompCompany          varchar(100),
    WorkersCompPolicyNum        varchar(100),
    AutoInsuranceCompany        varchar(100),
    AutoInsurancePolicyNum      varchar(100),
    VINS                        varchar(1000),
    Notes                       varchar(1000),
    Email                       varchar(100),
    IssuingState                varchar(100),
    License                     varchar(100),
    ExpirationDate              datetime,
    EQXCORE                     int,
    ICSTATUS                    int,
    PROFILESTATUS               int,
    ENROLLMENTINSTRUCTIONSTATUS int,
    UNIQUETAG                   varchar(20),
    EQXTAX                      int,
    INTEGRITY                   int,
    TCC                         int,
    ALERTTEST                   int,
    AUTOTERM                    int,
    ONBlue                      int,
    tGUID                       uniqueidentifier,
    BlueCustID                  varchar(50),
    BlueCardID                  varchar(50),
    DDCountry                   varchar(50),
    contractor_guid             uniqueidentifier,
    home_client_id              bigint,
    LASTEID                     int,
    ICSTATUS_MEMORY             int default 0                      not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Paper, 1=Electronic', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS_HISTORY',
     'COLUMN', 'EC1099'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS_HISTORY', 'COLUMN',
     'ONMONEYNETWORK'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS_HISTORY', 'COLUMN',
     'MONEYNETWORKSENT'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Sent', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS_HISTORY',
     'COLUMN', 'ONTC'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ICS_HISTORY', 'COLUMN',
     'INSCARDREADY'
go

exec sp_addextendedproperty 'MS_Description', '0=Nothing, 1=Checking, 2=Savings', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ICS_HISTORY', 'COLUMN', 'DDTYPE'
go

create table tbl_ICS_keepFor90Days_20251205
(
    ID                          int identity,
    CLIENTID                    int              not null,
    SID                         int              not null,
    EC1099                      int              not null,
    EQXID                       int              not null,
    EQXCORE                     int              not null,
    EQXTAX                      int              not null,
    INTEGRITY                   int              not null,
    TCC                         int              not null,
    CHECKQUE                    int              not null,
    ALERTTEST                   int              not null,
    AUTOTERM                    int              not null,
    UID                         int              not null,
    SS4                         int              not null,
    CHP                         int              not null,
    AZ                          int              not null,
    ONMONEYNETWORK              int              not null,
    MONEYNETWORKSENT            int              not null,
    MONEYNETWORKSENTDATE        datetime,
    CONTDATE                    datetime         not null,
    SUSPERM                     int              not null,
    AUDIT                       int              not null,
    ROLLUPID                    int              not null,
    SUSPEND                     int              not null,
    PASS                        int              not null,
    ICSTATUS                    int              not null,
    ICSTATUS_MEMORY             int              not null,
    PROFILESTATUS               int              not null,
    ENROLLMENTINSTRUCTIONSTATUS int              not null,
    CREATIONDATE                datetime         not null,
    MODIFYDATE                  datetime         not null,
    ONTC                        int              not null,
    ONBlue                      int              not null,
    DIRECTDEPOSIT               int              not null,
    INSCARDPRINTED              int              not null,
    INSCARDREADY                int              not null,
    ICAGREEMENT                 int              not null,
    W9FILE                      int              not null,
    OccAccPolicyInEffect        int              not null,
    ChargeAFee                  int              not null,
    ChargedFee                  int              not null,
    IDBusType                   int              not null,
    ICTypeID                    int              not null,
    DDTYPE                      int              not null,
    NEWHIREREADY                int              not null,
    NEWHIREDONE                 int              not null,
    tGUID                       uniqueidentifier not null,
    DOB                         datetime,
    TERMDATE                    datetime,
    TERMDELAY                   datetime,
    TCAccount                   varchar(50),
    BlueCustID                  varchar(50),
    BlueCardID                  varchar(50),
    ClientSpecificID            varchar(50),
    FNAME                       varchar(50),
    MNAME                       varchar(50),
    LNAME                       varchar(50)      not null,
    ADDR1                       varchar(50)      not null,
    ADDR2                       varchar(50),
    CITY                        varchar(50),
    STATE                       varchar(50),
    BASEDSTATE                  varchar(50),
    ZIP                         varchar(50),
    SSN                         varchar(100),
    TAXID                       varchar(50),
    CONTACT                     varchar(100),
    phHOME                      varchar(50),
    phWORK                      varchar(50),
    phWORKEXT                   varchar(50),
    phMOBILE                    varchar(50),
    phPAGER                     varchar(50),
    ACCTNUM                     varchar(50),
    ROUTINGNUM                  varchar(50),
    OCCAccCompany               varchar(100),
    OCCAccPolicyNum             varchar(100),
    WorkersCompCompany          varchar(100),
    WorkersCompPolicyNum        datetime,
    AutoInsuranceCompany        varchar(100),
    AutoInsurancePolicyNum      varchar(100),
    VINS                        varchar(1000),
    Notes                       varchar(1000),
    Email                       varchar(100),
    IssuingState                varchar(100),
    License                     varchar(100),
    ExpirationDate              datetime,
    UNIQUETAG                   varchar(20),
    LASTEID                     int,
    DDCountry                   varchar(50),
    home_client_id              bigint,
    contractor_guid             uniqueidentifier,
    auto_master_sent            int              not null,
    insured_id                  uniqueidentifier,
    partnerContractorId         uniqueidentifier not null
)
go

create table tbl_ICTYPE
(
    ID     int identity
        constraint PK_tbl_ICTYPE
            primary key
                with (fillfactor = 90),
    ICTYPE varchar(50) not null
)
go

create table tbl_IC_DEDUCTION_TAGS
(
    ID            int identity
        constraint PK_tbl_IC_DEDUCTION_TAGS
            primary key,
    ICDEDUCTIONID int                                                      not null,
    TYPE          int                                                      not null,
    TAG           nvarchar(256)                                            not null,
    CREATIONDATE  datetime
        constraint DF_tbl_IC_DEDUCTION_TAGS_CREATIONDATE default getdate() not null
)
go

create index IX_tbl_IC_DEDUCTION_TAGS_ICDEDUCTIONID
    on tbl_IC_DEDUCTION_TAGS (ICDEDUCTIONID, TYPE)
go

create table tbl_IC_Deduction_Post_Process
(
    ID           int identity
        constraint PK_tbl_IC_Deduction_Post_Process
            primary key,
    DONE         int
        constraint DF_tbl_IC_Deduction_Post_Process_DONE default 0         not null,
    TYPE         int                                                       not null,
    ICDID        int                                                       not null,
    AMT          money                                                     not null,
    CREATIONDATE datetime
        constraint DF_Table_1_CREATIONDTE default getdate()                not null,
    DONEDATE     datetime,
    RelatedICDID int
        constraint DF_tbl_IC_Deduction_Post_Process_RelatedICDID default 0 not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_IC_Deduction_Post_Process',
     'COLUMN', 'DONE'
go

exec sp_addextendedproperty 'MS_Description', '1=Status Update, 2=Amount Update, 3=Standing Expense Setup', 'SCHEMA',
     'dbo', 'TABLE', 'tbl_IC_Deduction_Post_Process', 'COLUMN', 'TYPE'
go

create index IX_tbl_IC_Deduction_Post_Process_done_type_incl1
    on tbl_IC_Deduction_Post_Process (DONE, TYPE) include (ICDID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_IC_Deduction_Post_Process_ddate_relicid
    on tbl_IC_Deduction_Post_Process (DONEDATE, RelatedICDID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_Ded_Post_Proc_done_incl_id_icid_dondt
    on tbl_IC_Deduction_Post_Process (DONE) include (ID, ICDID, DONEDATE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_Ded_Post_Proc_done_type_icid_incl1
    on tbl_IC_Deduction_Post_Process (DONE, TYPE, ICDID) include (ID, DONEDATE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_Ded_Post_Process_done_icid_incl_id_dndt
    on tbl_IC_Deduction_Post_Process (DONE, ICDID) include (ID, DONEDATE)
    with (fillfactor = 90)
go

create table tbl_IC_Deductions_History
(
    IDID              int identity
        constraint PK_tbl_IC_Deductions_History
            primary key,
    ID                int         not null,
    SYSTEM            int         not null,
    UID               int         not null,
    MODIFYDATE        datetime    not null,
    CREATIONDATE      datetime    not null,
    CLIENTID          int         not null,
    ICID              int         not null,
    ICID_ROLLIN       int         not null,
    CLIENTDEDUCTIONID int         not null,
    SUSPEND           int         not null,
    AUDIT             int         not null,
    AMOUNT            money       not null,
    VENDERID          varchar(50) not null,
    STATUS            int         not null,
    DURATION_TYPE     int         not null,
    NUMPAYMENTS       int         not null,
    ORIGINAL_AMT      money       not null,
    BALANCE           money       not null,
    REFERENCE1        varchar(50)
)
go

create table tbl_IC_LOCATIONS
(
    ID           int identity
        constraint PK_tbl_IC_LOCATIONS
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_IC_LOCATIONS_CREATIONDATE default getdate() not null,
    ICID         int                                                  not null,
    LID          int                                                  not null,
    ISAUTOMATIC  bit
        constraint DF_tbl_IC_LOCATIONS_ISAUTOMATIC default 1          not null,
    ELID         int
)
go

create index index_iclocations_icid
    on tbl_IC_LOCATIONS (ICID)
go

create index index_iclocations_lid
    on tbl_IC_LOCATIONS (LID)
go

create index IX_tbl_IC_LOCATIONS_lid_icid
    on tbl_IC_LOCATIONS (LID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_LOCATIONS_isauto_incl_icid_lid_elid
    on tbl_IC_LOCATIONS (ISAUTOMATIC) include (ICID, LID, ELID)
    with (fillfactor = 90)
go

create table tbl_IC_STATUS
(
    ID           int identity
        constraint PK_tbl_IC_STATUS
            primary key
                with (fillfactor = 80),
    CREATIONDATE datetime
        constraint DF_tbl_IC_STATUS_CREATIONDATE default getdate() not null,
    ICSTATUS     varchar(50)                                       not null
)
go

create table tbl_IMDs
(
    ID   int identity
        constraint PK_tbl_IMDs
            primary key,
    IMDs varchar(50) not null
)
go

create table tbl_IMPORTBUTTON
(
    ID       int identity
        constraint PK_tbl_IMPORTBUTTON
            primary key
                with (fillfactor = 90),
    CLIENTID int         not null,
    BUTTON   varchar(50) not null,
    STARTROW int         not null,
    STARTCOL int         not null
)
go

create table tbl_IMPORTDETAIL
(
    ID              int identity
        constraint PK_tbl_IMPORTDETAIL
            primary key
                with (fillfactor = 90),
    CLIENTID        int not null,
    DEDUCTPAYTYPEID int not null,
    COLUMNID        int,
    PLUSMINUS       int not null
)
go

create index IX_tbl_importdetail_cliid_plumin_colid_incl_id_dedpaytypeid
    on tbl_IMPORTDETAIL (CLIENTID, PLUSMINUS, COLUMNID) include (ID, DEDUCTPAYTYPEID)
    with (fillfactor = 90)
go

create index IX_tbl_IMPORTDETAIL_cliid_dedpytypid_plsmin_incl_id
    on tbl_IMPORTDETAIL (CLIENTID, DEDUCTPAYTYPEID, PLUSMINUS) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_IMPORTDETAIL_plsmin_incl_id_cliid_dedpaytypid
    on tbl_IMPORTDETAIL (PLUSMINUS) include (ID, CLIENTID, DEDUCTPAYTYPEID)
    with (fillfactor = 90)
go

create index IX_tbl_IMPORTDETAIL_dedpaytypeid_plsmin_incl_id
    on tbl_IMPORTDETAIL (DEDUCTPAYTYPEID, PLUSMINUS) include (ID)
    with (fillfactor = 90)
go

create table tbl_INVOICES_HISTORY__DELETE_LOG
(
    ID                      bigint identity,
    tbl_INVOICES_HISTORY_ID int          not null,
    DELETED_ON              datetime     not null,
    DELETED_REASON          varchar(max) not null,
    DELETED_REASON_ID       int          not null,
    PP                      int          not null,
    NEW                     int          not null,
    FUNDING                 int          not null,
    TYPE                    int          not null,
    CLIENTID                int          not null,
    PAYPERIOD               int          not null,
    IMPORTED                int          not null,
    BANKID                  int          not null,
    UID                     int          not null,
    PRINTED                 int          not null,
    CHECK_DATE              datetime     not null,
    PERIODENDING            datetime     not null,
    CREATIONDATE            datetime     not null,
    FUNDINGDATE             datetime,
    IMPORTSTART             datetime,
    IMPORTEND               datetime,
    FUNDINGAMT              money,
    PENDINGAMT              money,
    ManifestStatus          int          not null
)
go

create table tbl_IVR_QUEUE
(
    ID           int identity
        constraint PK_tbl_IVR_QUEUE
            primary key,
    THESERVICE   int                                               not null,
    CHARGE       int
        constraint DF_tbl_IVR_QUEUE_CHARGE default 0               not null,
    SENT         int
        constraint DF_tbl_IVR_QUEUE_BATCH default 0                not null,
    CREATIONDATE datetime
        constraint DF_tbl_IVR_QUEUE_CREATIONDATE default getdate() not null,
    SENTDATE     datetime,
    THEYEAR      int
        constraint DF_tbl_IVR_QUEUE_YEAR default 0                 not null,
    SSN          varchar(200)                                      not null,
    CARDNUM      varchar(200)                                      not null,
    CVV          varchar(200)                                      not null,
    CARDMONTH    varchar(200)                                      not null,
    CARDYEAR     varchar(200)                                      not null,
    MRESULT      varchar(100),
    AMT          money                                             not null
)
go

exec sp_addextendedproperty 'MS_Description', '1=YTD, 2=1099', 'SCHEMA', 'dbo', 'TABLE', 'tbl_IVR_QUEUE', 'COLUMN',
     'THESERVICE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, -1=Fail, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_IVR_QUEUE',
     'COLUMN', 'CHARGE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_IVR_QUEUE', 'COLUMN', 'SENT'
go

create table tbl_IVR_SERVICE
(
    ID            int identity
        constraint PK_tbl_IVR_SERVICE
            primary key,
    CLIENTID      int                                        not null,
    SESSION_START datetime
        constraint DF_Table_1_CREATIONDATE default getdate() not null,
    SESSION_STOP  datetime,
    DOB           datetime                                   not null,
    SSN           varchar(100)                               not null
)
go

create table tbl_LOCATION_CLASS
(
    ID                int identity
        constraint PK_tbl_LOCATION_CLASS
            primary key,
    LOCATIONID        int not null,
    TerritoryClass    nvarchar(max),
    RegionClass       nvarchar(max),
    BusinessUnitClass nvarchar(max),
    CorporateClass    nvarchar(max),
    CompanyClass      nvarchar(max),
    CustomClass1      nvarchar(max),
    CustomClass2      nvarchar(max)
)
go

create table tbl_LOGIN
(
    ID          int identity
        constraint PK_tbl_LOGIN
            primary key
                with (fillfactor = 90),
    UID         int                                           not null,
    IPADDRESS   varchar(50)                                   not null,
    BROWSER     varchar(200)                                  not null,
    TIMECREATED datetime
        constraint DF_tbl_LOGIN_TIMECREATED default getdate() not null
)
go

create table tbl_LegacySettlementTables
(
    ID           int identity
        constraint PK_tbl_LegacySettlementTables
            primary key,
    CLIENTID     int                                                            not null,
    LOCATIONID   int
        constraint DF__tbl_Legac__LOCAT__78A86945 default 0                     not null,
    CREATIONDATE datetime
        constraint DF_tbl_LegacySettlementTables_CREATIONDATE default getdate() not null,
    TABLENAME    varchar(100)                                                   not null
)
go

create table tbl_MASTER_DEDUCTIONS
(
    ID                        int identity
        constraint PK_tbl_MASTER_DEDUCTIONS_1
            primary key,
    CATEGORYID                int
        constraint DF_tbl_MASTER_DEDUCTIONS_CATEGORYID default 0                                   not null,
    AGENCY_VID                int
        constraint DF_tbl_MASTER_DEDUCTIONS_AGENCYID default 0                                     not null,
    VENDERID                  int
        constraint DF_tbl_MASTER_DEDUCTIONS_VENDERID default 0                                     not null,
    ACH_IMPORT                int
        constraint DF_tbl_MASTER_DEDUCTIONS_ACH_IMPORT default 0                                   not null,
    CREATIONDATE              datetime
        constraint DF_tbl_MASTER_DEDUCTIONS_CREATIONDATE default getdate()                         not null,
    DEDUCTION                 varchar(100)                                                         not null,
    COST                      money                                                                not null,
    DEDUCTION_TYPE            int                                                                  not null,
    MDLINKID                  int
        constraint DF_tbl_MASTER_DEDUCTIONS_MDLINKID default 0                                     not null,
    NAME                      varchar(50),
    ADDRESS1                  varchar(50),
    ADDRESS2                  varchar(50),
    CITY                      varchar(50),
    STATE                     varchar(50)                                                          not null,
    ZIP                       varchar(50),
    ACH_Template              int
        constraint DF_tbl_MASTER_DEDUCTIONS_ACH_Template default 0                                 not null,
    ROUTING                   varchar(50),
    ACCOUNT                   varchar(50),
    CCNUM                     varchar(50),
    TARGET_AMT                money
        constraint DF_tbl_MASTER_DEDUCTIONS_TARGET_AMT default 0                                   not null,
    WEEKLY_AMT                money
        constraint DF_tbl_MASTER_DEDUCTIONS_WEEKLY_AMT default 0                                   not null,
    RELEASE_DATE              datetime,
    CDImport                  int
        constraint DF_tbl_MASTER_DEDUCTIONS_CDImport default 0                                     not null,
    ICDDeactivateBeforeImport int
        constraint DF_tbl_MASTER_DEDUCTIONS_CDDeactivateBeforeImport default 1                     not null,
    country_code              nvarchar(2),
    insurance_product_id      uniqueidentifier,
    api_client_id             varchar(50)
        constraint df_tbl_master_deductions_api_client_id default replace(lower(newid()), '-', '') not null,
    partnerId                 int
        constraint df_tbl_master_deductions_partnerId default 0                                    not null,
    deductionId               uniqueidentifier
        constraint df_tbl_master_deductions_deductionId default newid()                            not null
)
go

create table MasterDeductionCharges
(
    Id                        int identity
        constraint PK_MasterDeductionCharges
            primary key,
    MasterDeductionId         int                                           not null
        constraint FK_MasterDeductionCharges_tbl_MASTER_DEDUCTIONS
            references tbl_MASTER_DEDUCTIONS,
    ChargeToMasterDeductionId int                                           not null
        constraint FK_MasterDeductionCharges_tbl_MASTER_DEDUCTIONS1
            references tbl_MASTER_DEDUCTIONS,
    Amount                    money                                         not null,
    ChargeTypeId              int                                           not null
        constraint FK_MasterDeductionCharges_ChargeTypes
            references ChargeTypes,
    IsActive                  bit
        constraint DF_MasterDeductionCharges_IsActive default 1             not null,
    CreationDate              datetime
        constraint DF_MasterDeductionCharges_CreationDate default getdate() not null
)
go

create table tbl_CLIENT_DEDUCTIONS
(
    ID                         int identity
        constraint PK_tbl_MASTER_DEDUCTIONS
            primary key
                with (fillfactor = 90),
    CLIENTID                   int                                         not null,
    STATUS                     int                                         not null,
    MASTERDEDUCTIONID          int                                         not null
        constraint FK_tbl_CLIENT_DEDUCTIONS_tbl_MASTER_DEDUCTIONS
            references tbl_MASTER_DEDUCTIONS
            on update cascade on delete cascade,
    CHARGE                     money                                       not null,
    SHOW                       int                                         not null,
    VENDORID                   int
        constraint DF_tbl_CLIENT_DEDUCTIONS_VENDORID default 0             not null,
    ONBOARD_PREAPPROVED        int
        constraint DF_tbl_CLIENT_DEDUCTIONS_ONBOARD_PREAPPROVED default 0  not null,
    ONBOARD_DISPLAY            int
        constraint DF_tbl_CLIENT_DEDUCTIONS_ONBOARD_DISPLAY default 0      not null,
    AMOUNT                     money
        constraint DF_tbl_CLIENT_DEDUCTIONS_AMOUNT default 0,
    DURATION_TYPE              int
        constraint DF_tbl_CLIENT_DEDUCTIONS_DURATION_TYPE default 0,
    NUMPAYMENTS                int
        constraint DF_tbl_CLIENT_DEDUCTIONS_NUMPAYMENTS default 0,
    BALANCE                    money
        constraint DF_tbl_CLIENT_DEDUCTIONS_BALANCE default 0,
    ORIGINAL_AMT               money
        constraint DF_tbl_CLIENT_DEDUCTIONS_ORIGINAL_AMT default 0,
    AuthType                   int
        constraint DF_tbl_CLIENT_DEDUCTIONS_AuthType default 1             not null,
    ABEDocID                   int
        constraint DF_tbl_CLIENT_DEDUCTIONS_ABEDocID default 0             not null,
    PartPay                    int
        constraint DF_tbl_CLIENT_DEDUCTIONS_PartPay default 1              not null,
    ExpSkip                    int
        constraint DF_tbl_CLIENT_DEDUCTIONS_ExpSkip default 1              not null,
    SHOW_IN_IC_DEDUCTION       int
        constraint DF_tbl_CLIENT_DEDUCTIONS_SHOW_IN_IC_DEDUCTION default 1 not null,
    auto_deduct_for_paytype_id int
)
go

exec sp_addextendedproperty 'MS_Description', '0=Non-Required, 1=Required', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_CLIENT_DEDUCTIONS', 'COLUMN', 'AuthType'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENT_DEDUCTIONS',
     'COLUMN', 'PartPay'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENT_DEDUCTIONS',
     'COLUMN', 'ExpSkip'
go

create index IX_tbl_CLIENT_DEDUCTIONS_MASTERDEDUCTIONID
    on tbl_CLIENT_DEDUCTIONS (MASTERDEDUCTIONID)
go

create index _dta_index_tbl_CLIENT_DEDUCTIONS_10_734625660__K1_K4_K7
    on tbl_CLIENT_DEDUCTIONS (ID, MASTERDEDUCTIONID, VENDORID)
go

create index IX_tbl_CLIENT_DEDUCTIONS_cliid_mastdedid
    on tbl_CLIENT_DEDUCTIONS (CLIENTID, MASTERDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_DEDUCTIONS_cliid_status_show_autoded
    on tbl_CLIENT_DEDUCTIONS (CLIENTID, STATUS, SHOW, auto_deduct_for_paytype_id)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_DEDUCTIONS_cliid_vendid
    on tbl_CLIENT_DEDUCTIONS (CLIENTID, VENDORID)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_DEDUCTIONS_status_show_incl1
    on tbl_CLIENT_DEDUCTIONS (STATUS, SHOW) include (ID, MASTERDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_DEDUCTIONS_show_incl1
    on tbl_CLIENT_DEDUCTIONS (SHOW) include (ID, MASTERDEDUCTIONID, AuthType)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_DEDUCTIONS_cliid_show
    on tbl_CLIENT_DEDUCTIONS (CLIENTID, SHOW)
    with (fillfactor = 90)
go

grant delete, insert, update on tbl_CLIENT_DEDUCTIONS to svc_dedcoord_uat
go

create table tbl_CLIENT_PAYTYPES
(
    ID                    int identity
        constraint PK_tbl_MASTER_PAYTYPES
            primary key
                with (fillfactor = 90),
    CLIENTID              int                                     not null,
    STATUS                int                                     not null,
    TENNINETYNINE         int
        constraint DF_tbl_CLIENT_PAYTYPES_TENNINETYNINE default 1 not null,
    TYPEID                int
        constraint DF_tbl_CLIENT_PAYTYPES_TYPEID default 0        not null,
    PAYTYPE               varchar(50)                             not null,
    ClientDeductionId     int
        constraint FK_tbl_CLIENT_PAYTYPES_tbl_CLIENT_DEDUCTIONS
            references tbl_CLIENT_DEDUCTIONS,
    WithholdingPercentage decimal(6, 3),
    WithholdingState      varchar(2)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_CLIENT_PAYTYPES', 'COLUMN',
     'TENNINETYNINE'
go

create index IX_tbl_client_paytypes_status_incl_id_paytype
    on tbl_CLIENT_PAYTYPES (STATUS) include (ID, PAYTYPE)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_PAYTYPES_wholdstate_incl_id_clidedid
    on tbl_CLIENT_PAYTYPES (WithholdingState) include (ID, ClientDeductionId)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_PAYTYPES_clidedid_incl_id
    on tbl_CLIENT_PAYTYPES (ClientDeductionId) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_PAYTYPES_cliid_status
    on tbl_CLIENT_PAYTYPES (CLIENTID, STATUS)
    with (fillfactor = 90)
go

create index IX_tbl_CLIENT_PAYTYPES_status_incl1
    on tbl_CLIENT_PAYTYPES (STATUS) include (ID, PAYTYPE, ClientDeductionId, WithholdingPercentage, WithholdingState)
    with (fillfactor = 90)
go

create table tbl_IC_DEDUCTIONS
(
    ID                 int identity
        constraint PK_tbl_IC_DEDUCTIONS
            primary key
                with (fillfactor = 90),
    SYSTEM             int
        constraint DF_tbl_IC_DEDUCTIONS_SYSTEM default 0                 not null,
    UID                int
        constraint DF_tbl_IC_DEDUCTIONS_UID default 0                    not null,
    MODIFYDATE         datetime
        constraint DF_tbl_IC_DEDUCTIONS_MODIFYDATE default getdate()     not null,
    CREATIONDATE       datetime
        constraint DF_tbl_IC_DEDUCTIONS_CREATIONDATE default getdate()   not null,
    CLIENTID           int                                               not null,
    ICID               int                                               not null,
    ICID_ROLLIN        int
        constraint DF_tbl_IC_DEDUCTIONS_ICID_ROLLIN_1 default 0          not null,
    CLIENTDEDUCTIONID  int                                               not null
        constraint FK_tbl_IC_DEDUCTIONS_tbl_CLIENT_DEDUCTIONS
            references tbl_CLIENT_DEDUCTIONS
            on update cascade on delete cascade,
    SUSPEND            int
        constraint DF_tbl_IC_DEDUCTIONS_SUSPEND default 0                not null,
    AUDIT              int
        constraint DF_tbl_IC_DEDUCTIONS_AUDIT default 0                  not null,
    AMOUNT             money                                             not null,
    VENDERID           varchar(50)                                       not null
        constraint DF_tbl_IC_DEDUCTIONS_VENDERID
            check ([VENDERID] <> N''),
    STATUS             int                                               not null,
    DURATION_TYPE      int                                               not null,
    NUMPAYMENTS        int                                               not null,
    ORIGINAL_AMT       money                                             not null,
    BALANCE            money                                             not null,
    REFERENCE1         varchar(50),
    IMMEDIATEREQUEST   varchar(50)
        constraint DF_tbl_IC_DEDUCTIONS_IMMEDIATEREQUEST default 'false' not null,
    ESERVID            int,
    PROGRAMREFERENCE   varchar(50)
        constraint DF_tbl_IC_DEDUCTIONS_PROGRAMREFERENCE default 0,
    ABEDocID           int
        constraint DF_tbl_IC_DEDUCTIONS_ABEDocID default 0               not null,
    ChildSupport       int
        constraint DF_tbl_IC_DEDUCTIONS_ChildSupport default 0           not null,
    CaseNumber         varchar(50),
    CaseNumberOverride varchar(50),
    FIPS               varchar(50),
    minvalue           money
        constraint df_tbl_ic_deductions_minvalue default 0               not null,
    maxvalue           money
        constraint df_tbl_ic_deductions_maxvalue default 0               not null,
    ReferenceId        varchar(50)
        constraint df_tbl_ic_deductions_referenceid default ''           not null,
    AssociatedIDs      varchar(4000)
)
go

create index IX_tbl_IC_DEDUCTIONS_CLIENTDEDUCTIONID
    on tbl_IC_DEDUCTIONS (CLIENTDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_susp_stat_incl1
    on tbl_IC_DEDUCTIONS (CLIENTID, SUSPEND, STATUS) include (ID, ICID, CLIENTDEDUCTIONID, AMOUNT, VENDERID,
                                                              DURATION_TYPE, NUMPAYMENTS, ORIGINAL_AMT, BALANCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_ICID
    on tbl_IC_DEDUCTIONS (ICID)
    with (fillfactor = 90)
go

create index IC_tbl_IC_DEDUCTIONS_status_incl3
    on tbl_IC_DEDUCTIONS (STATUS) include (ICID, CLIENTDEDUCTIONID, BALANCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_CLIENTID_INCL_1
    on tbl_IC_DEDUCTIONS (CLIENTID) include (ID, SYSTEM, UID, MODIFYDATE, CREATIONDATE, ICID, CLIENTDEDUCTIONID, AUDIT,
                                             AMOUNT, VENDERID, STATUS, DURATION_TYPE, NUMPAYMENTS, ORIGINAL_AMT,
                                             BALANCE, REFERENCE1, PROGRAMREFERENCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_icid_susp_status_incl1
    on tbl_IC_DEDUCTIONS (CLIENTID, ICID, SUSPEND, STATUS) include (ID, CLIENTDEDUCTIONID, AUDIT, AMOUNT, VENDERID,
                                                                    DURATION_TYPE, NUMPAYMENTS, ORIGINAL_AMT, BALANCE,
                                                                    ChildSupport)
    with (fillfactor = 90)
go

create index _dta_index_tbl_IC_DEDUCTIONS_10_1176844867__K13_K1_K7_K9_18
    on tbl_IC_DEDUCTIONS (VENDERID, ID, ICID, CLIENTDEDUCTIONID) include (BALANCE)
go

create index _dta_index_tbl_IC_DEDUCTIONS_10_1176844867__K13_K9_K1_K7_18
    on tbl_IC_DEDUCTIONS (VENDERID, CLIENTDEDUCTIONID, ID, ICID) include (BALANCE)
go

create index IC_tbl_IC_DEDUCTIONS_clidedid_status_incl2
    on tbl_IC_DEDUCTIONS (CLIENTDEDUCTIONID, STATUS) include (ICID, BALANCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONScliid_crdate_incl_icid_icidroll
    on tbl_IC_DEDUCTIONS (CLIENTID, CREATIONDATE) include (ICID, ICID_ROLLIN)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_icid_status_durtype_cliid_incl1
    on tbl_IC_DEDUCTIONS (ICID, STATUS, DURATION_TYPE, CLIENTID) include (ID, CLIENTDEDUCTIONID, VENDERID, ORIGINAL_AMT, BALANCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_stat_incl1
    on tbl_IC_DEDUCTIONS (CLIENTID, STATUS) include (ID, CLIENTDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_icid_aud_stat_incl_amt
    on tbl_IC_DEDUCTIONS (ICID, AUDIT, STATUS) include (AMOUNT)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_stat_incl2
    on tbl_IC_DEDUCTIONS (CLIENTID, STATUS) include (ID, ICID, CLIENTDEDUCTIONID, AMOUNT)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_amt_status_incl_1
    on tbl_IC_DEDUCTIONS (CLIENTID, AMOUNT, STATUS) include (ID, CLIENTDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_icid_stat_incl_icidrl
    on tbl_IC_DEDUCTIONS (CLIENTID, ICID, STATUS) include (ICID_ROLLIN)
    with (fillfactor = 90)
go

create index IX_tbl_ic_ded_icid_roll_incl_id
    on tbl_IC_DEDUCTIONS (ICID_ROLLIN) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_icded_clidedid_clidid
    on tbl_IC_DEDUCTIONS (CLIENTDEDUCTIONID, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_icid_clidedid_status_incl1
    on tbl_IC_DEDUCTIONS (ICID, CLIENTDEDUCTIONID, STATUS) include (ID, AMOUNT)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_status_incl_id_numpmts
    on tbl_IC_DEDUCTIONS (CLIENTID, STATUS) include (ID, NUMPAYMENTS)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_numpmts_crtdt_incl1
    on tbl_IC_DEDUCTIONS (NUMPAYMENTS, CREATIONDATE) include (ID, ICID, CLIENTDEDUCTIONID, ORIGINAL_AMT, BALANCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_icid_susp_stts_incl1
    on tbl_IC_DEDUCTIONS (CLIENTID, ICID, SUSPEND, STATUS) include (ID, CLIENTDEDUCTIONID, AUDIT, AMOUNT, VENDERID,
                                                                    DURATION_TYPE, NUMPAYMENTS, ORIGINAL_AMT, BALANCE,
                                                                    ChildSupport, minvalue, maxvalue)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_icid_sspnd_icidrlin_incl_1
    on tbl_IC_DEDUCTIONS (CLIENTID, ICID, SUSPEND, STATUS, ICID_ROLLIN) include (ID, CLIENTDEDUCTIONID, AMOUNT,
                                                                                 VENDERID, DURATION_TYPE, NUMPAYMENTS,
                                                                                 ORIGINAL_AMT, BALANCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_icid_status_incl1
    on tbl_IC_DEDUCTIONS (ICID, STATUS) include (ID, CLIENTDEDUCTIONID, AMOUNT, DURATION_TYPE, BALANCE)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_clidedid_status_incl_icid
    on tbl_IC_DEDUCTIONS (CLIENTID, CLIENTDEDUCTIONID, STATUS) include (ICID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_cliid_clidedid_status_vendid_incl_id
    on tbl_IC_DEDUCTIONS (CLIENTID, CLIENTDEDUCTIONID, STATUS, VENDERID) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_IC_DEDUCTIONS_icid_susp_stts_incl_1
    on tbl_IC_DEDUCTIONS (ICID, SUSPEND, STATUS) include (CLIENTDEDUCTIONID, AMOUNT, BALANCE, IMMEDIATEREQUEST)
    with (fillfactor = 90)
go

 
 
 
CREATE trigger [dbo].[tbl_IC_DEDUCTIONS_InsuranceQueue] on [dbo].[tbl_IC_DEDUCTIONS]
    after update
    as
    begin
        IF (@@ROWCOUNT = 0)
            RETURN;
 
        SET NOCOUNT ON;
 
        if exists(select * from inserted) and exists(select * from deleted)
            begin
                if update(status)
                    begin
                        insert into InsuranceDeductionQueue(Status, DeductionId, StmClientId, TriggeredBy, ContractorId,
                                                            InsuredId)
                        select case when i.status = 1 then 'active' else 'inactive' end,
                               i.id,
                               ic.clientid,
                               case when i.status = 1 then 'DeductionActivated' else 'DeductionTerminated' end,
                               ic.contractor_guid,
                               ic.insured_id
                        from inserted i (nolock)
                                 inner join tbl_ics ic (nolock) on ic.id = i.icid
                                 inner join tbl_client_deductions cd (nolock) on cd.id = i.clientdeductionid
                                 inner join tbl_master_deductions md (nolock) on md.id = cd.masterdeductionid
                                 inner join tbl_categories c (nolock) on c.id = md.categoryid
                        where ic.insured_id is not null
                          and c.IS_IC_INSURE_CATEGORY = 1
                        group by i.status, i.id, ic.clientid, ic.contractor_guid, ic.insured_id
                    end
            end
    end

go

grant delete, insert, update on tbl_IC_DEDUCTIONS to svc_dedcoord_uat
go

create index IX_tbl_MASTER_DEDUCTIONS_DEDUCTION
    on tbl_MASTER_DEDUCTIONS (DEDUCTION)
go

create index _dta_index_tbl_MASTER_DEDUCTIONS_10_1792762606__K2_K1_7
    on tbl_MASTER_DEDUCTIONS (CATEGORYID, ID) include (DEDUCTION)
go

create index _dta_index_tbl_MASTER_DEDUCTIONS_10_1792762606__K1_K7
    on tbl_MASTER_DEDUCTIONS (ID, DEDUCTION)
go

create index _dta_index_tbl_MASTER_DEDUCTIONS_10_1792762606__K17_K2_K1_4
    on tbl_MASTER_DEDUCTIONS (CCNUM, CATEGORYID, ID) include (VENDERID)
go

create index _dta_index_tbl_MASTER_DEDUCTIONS_10_1792762606__K4_K1
    on tbl_MASTER_DEDUCTIONS (VENDERID, ID)
go

create index IX_tbl_master_deductions_deduction_name_incl_id
    on tbl_MASTER_DEDUCTIONS (DEDUCTION, NAME) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_master_deductions_catid_dedtype_incl_id
    on tbl_MASTER_DEDUCTIONS (CATEGORYID, DEDUCTION_TYPE) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_MASTER_DEDUCTIONS_dedtype_incl_id
    on tbl_MASTER_DEDUCTIONS (DEDUCTION_TYPE) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_MASTER_DEDUCTIONS_ctgid_incl1
    on tbl_MASTER_DEDUCTIONS (CATEGORYID) include (ID, ACH_IMPORT, DEDUCTION, ACH_Template)
    with (fillfactor = 90)
go

create index IX_tbl_MASTER_DEDUCTIONS_catid_incl1
    on tbl_MASTER_DEDUCTIONS (CATEGORYID) include (ID, AGENCY_VID, VENDERID, ACH_IMPORT, CREATIONDATE, DEDUCTION, COST,
                                                   DEDUCTION_TYPE, MDLINKID, NAME, ADDRESS1, ADDRESS2, CITY, STATE, ZIP,
                                                   ACH_Template, ROUTING, ACCOUNT, CCNUM, TARGET_AMT, WEEKLY_AMT,
                                                   RELEASE_DATE, CDImport, ICDDeactivateBeforeImport, country_code,
                                                   insurance_product_id, api_client_id)
    with (fillfactor = 90)
go

grant delete, insert, update on tbl_MASTER_DEDUCTIONS to svc_dedcoord_uat
go

create table tbl_MASTER_DEDUCTIONS_APPROVED
(
    ID                int identity
        constraint PK_tbl_MASTER_DEDUCTIONS_APPROVED
            primary key,
    ISNEW             int
        constraint DF_tbl_MASTER_DEDUCTIONS_APPROVED_ISNEW default 0                not null,
    MASTERDEDUCTIONID int                                                           not null,
    ICID              int                                                           not null,
    APPROVED          int
        constraint DF_tbl_MASTER_DEDUCTIONS_APPROVED_APPROVED default 0             not null,
    CREATIONDATE      datetime
        constraint DF_tbl_MASTER_DEDUCTIONS_APPROVED_CREATIONDATE default getdate() not null,
    UPDATEDATE        datetime,
    DEDUCTION         varchar(100)                                                  not null
)
go

create index IX_tbl_MASTER_DEDUCTIONS_APPROVED_ICID
    on tbl_MASTER_DEDUCTIONS_APPROVED (ICID)
go

create index IX_tbl_MASTER_DEDUCTIONS_APPROVED_MASTERDEDUCTIONID
    on tbl_MASTER_DEDUCTIONS_APPROVED (MASTERDEDUCTIONID)
go

create table tbl_MASTER_DOCUMENTS
(
    ID           int identity
        constraint PK_tbl_MASTER_DOCUMENTS
            primary key,
    CATEGORYID   int                                                      not null
        constraint FK_tbl_MASTER_DOCUMENTS_tbl_DOCUMENT_CATEGORYS
            references tbl_DOCUMENT_CATEGORYS,
    UID          int                                                      not null,
    ACTIVE       int
        constraint DF_tbl_MASTER_DOCUMENTS_ACTIVE default 1               not null,
    CREATIONDATE datetime
        constraint DF_tbl_MASTER_DOCUMENTS_CREATIONDATE default getdate() not null,
    DOCUMENT     varchar(200)                                             not null,
    DOCFILE      varchar(200)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_MASTER_DOCUMENTS', 'COLUMN',
     'ACTIVE'
go

create table tbl_DOCUMENTS
(
    ID                   int identity
        constraint PK_tbl_DOCUMENTS
            primary key,
    DOCTYPE              int                                       not null
        constraint FK_tbl_DOCUMENTS_tbl_MASTER_DOCUMENTS
            references tbl_MASTER_DOCUMENTS,
    USED                 int
        constraint DF_tbl_DOCUMENTS_USED default 0                 not null,
    AUDIT                int
        constraint DF_tbl_DOCUMENTS_AUDIT_1 default 0              not null,
    ICID                 int,
    BOXNUMBER            varchar(10)                               not null,
    PAGECOUNT            int                                       not null,
    CREATIONDATE         datetime
        constraint DF_tbl_DOCUMENTS_CREATIONDATE default getdate() not null,
    SCANDATE             datetime                                  not null,
    SCANOPERATOR         varchar(50)                               not null,
    INDEXER              varchar(50)                               not null,
    IMAGEPATH            varchar(100)                              not null,
    OLD_ICID             int
        constraint DF_tbl_documents_OLD_ICID default 0             not null,
    OLD_ICID_CHANGE_DATE datetime
)
go

exec sp_addextendedproperty 'MS_Description', '0=NOT USED, 1=USED', 'SCHEMA', 'dbo', 'TABLE', 'tbl_DOCUMENTS', 'COLUMN',
     'USED'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Complete', 'SCHEMA', 'dbo', 'TABLE', 'tbl_DOCUMENTS', 'COLUMN',
     'AUDIT'
go

create index _dta_index_tbl_DOCUMENTS_6_2025826329__K5_K3
    on tbl_DOCUMENTS (ICID, USED)
go

create table tbl_MDSPreEnrollment
(
    ID           int identity
        constraint PK_tbl_MDSPreEnrollment
            primary key,
    ACTIVE       int
        constraint DF_tbl_MDSPreEnrollment_ACTIVE default 0               not null,
    LID          int
        constraint DF_tbl_MDSPreEnrollment_LID default 0                  not null,
    CREATIONDATE datetime
        constraint DF_tbl_MDSPreEnrollment_CREATIONDATE default getdate() not null,
    FNAME        varchar(100),
    LNAME        varchar(100),
    ADDR1        varchar(100),
    ADDR2        varchar(100),
    CITY         varchar(100),
    STATE        varchar(50),
    ZIP          varchar(50),
    EMAIL        varchar(200),
    SSN          varchar(100),
    DOB          varchar(100),
    PHONE        varchar(100),
    CELL         varchar(100),
    VIOLATIONS   varchar(50),
    EDUCATION    varchar(50),
    REFERRED     varchar(50),
    LICSTATE     varchar(50),
    LICNUMBER    varchar(50),
    LICDATE      varchar(50),
    LICTYPE      varchar(50),
    HAZMAT       varchar(50),
    DENIEDLIC    varchar(50),
    SUSPENDLIC   varchar(50),
    BENNAME      varchar(100),
    BENRELATION  varchar(100),
    BENADDRESS   varchar(100),
    BENCITY      varchar(100),
    BENSTATE     varchar(50),
    BENZIP       varchar(50),
    VIN          varchar(100),
    VEHICLE      varchar(100),
    THEYEAR      varchar(50),
    VEHREG       varchar(50),
    CUREMP       varchar(50),
    COMP1        varchar(100),
    COMP1ADDR1   varchar(100),
    COMP1ADDR2   varchar(100),
    COMP1CITY    varchar(100),
    COMP1STATE   varchar(50),
    COMP1ZIP     varchar(50),
    COMP1PHONE   varchar(50),
    COMP1CONT    varchar(50),
    SDATE        varchar(50),
    EDATE        varchar(50),
    POSITION     varchar(50),
    LEAVEREASON  varchar(200),
    SALARY       varchar(50),
    SUBFMCSR     varchar(50),
    SUBDOT       varchar(50),
    COMP2        varchar(100),
    COMP2ADDR1   varchar(100),
    COMP2ADDR2   varchar(100),
    COMP2CITY    varchar(100),
    COMP2STATE   varchar(50),
    COMP2ZIP     varchar(50),
    COMP2PHONE   varchar(50),
    COMP2CONT    varchar(50),
    SDATE2       varchar(50),
    EDATE2       varchar(50),
    POSITION2    varchar(50),
    LEAVEREASON2 varchar(200),
    SALARY2      varchar(50),
    SUBFMCSR2    varchar(50),
    SUBDOT2      varchar(50),
    COMP3        varchar(100),
    COMP3ADDR1   varchar(100),
    COMP3ADDR2   varchar(100),
    COMP3CITY    varchar(100),
    COMP3STATE   varchar(50),
    COMP3ZIP     varchar(50),
    COMP3PHONE   varchar(50),
    COMP3CONT    varchar(50),
    SDATE3       varchar(50),
    EDATE3       varchar(50),
    POSITION3    varchar(50),
    LEAVEREASON3 varchar(200),
    SALARY3      varchar(50),
    SUBFMCSR3    varchar(50),
    SUBDOT3      varchar(50),
    COMP4        varchar(100),
    COMP4ADDR1   varchar(100),
    COMP4ADDR2   varchar(100),
    COMP4CITY    varchar(100),
    COMP4STATE   varchar(50),
    COMP4ZIP     varchar(50),
    COMP4PHONE   varchar(50),
    COMP4CONT    varchar(50),
    SDATE4       varchar(50),
    EDATE4       varchar(50),
    POSITION4    varchar(50),
    LEAVEREASON4 varchar(200),
    SALARY4      varchar(50),
    SUBFMCSR4    varchar(50),
    SUBDOT4      varchar(50),
    COMP5        varchar(100),
    COMP5ADDR1   varchar(100),
    COMP5ADDR2   varchar(100),
    COMP5CITY    varchar(100),
    COMP5STATE   varchar(50),
    COMP5ZIP     varchar(50),
    COMP5PHONE   varchar(50),
    COMP5CONT    varchar(50),
    SDATE5       varchar(50),
    EDATE5       varchar(50),
    POSITION5    varchar(50),
    LEAVEREASON5 varchar(200),
    SALARY5      varchar(50),
    SUBFMCSR5    varchar(50),
    SUBDOT5      varchar(50),
    COMP6        varchar(100),
    COMP6ADDR1   varchar(100),
    COMP6ADDR2   varchar(100),
    COMP6CITY    varchar(100),
    COMP6STATE   varchar(50),
    COMP6ZIP     varchar(50),
    COMP6PHONE   varchar(50),
    COMP6CONT    varchar(50),
    SDATE6       varchar(50),
    EDATE6       varchar(50),
    POSITION6    varchar(50),
    LEAVEREASON6 varchar(200),
    SALARY6      varchar(50),
    SUBFMCSR6    varchar(50),
    SUBDOT6      varchar(50),
    AUTH         varchar(50),
    UNDER        varchar(50),
    CERT         varchar(50)
)
go

exec sp_addextendedproperty 'MS_Description', '0=New, 1=Active, 2=Inactive, 3=E-Sign, 4=Paper', 'SCHEMA', 'dbo',
     'TABLE', 'tbl_MDSPreEnrollment', 'COLUMN', 'ACTIVE'
go

create table tbl_MODEVENTS
(
    ID           int identity
        constraint PK_tbl_MODEVENTS
            primary key
                with (fillfactor = 90),
    UID          int                                                 not null,
    TICKER       int
        constraint DF_tbl_MODEVENTS_TICKER_1 default 1               not null,
    CLIENTID     int                                                 not null,
    CREATIONDATE datetime
        constraint DF_tbl_paysubmissions_timestamp default getdate() not null,
    DESCR        varchar(50)                                         not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Off, 1=On', 'SCHEMA', 'dbo', 'TABLE', 'tbl_MODEVENTS', 'COLUMN',
     'TICKER'
go

create index _dta_index_tbl_MODEVENTS_6_443916703__K4_K6_1_3_5
    on tbl_MODEVENTS (CLIENTID, DESCR) include (ID, TICKER, CREATIONDATE)
go

create index IX_tbl_MODEVENTS_cliid_crdt_desc_incl_id
    on tbl_MODEVENTS (CLIENTID, CREATIONDATE, DESCR) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_MODEVENTS_desc_crdt
    on tbl_MODEVENTS (DESCR, CREATIONDATE)
    with (fillfactor = 90)
go

create table tbl_ManifestBatch
(
    ID           int identity
        constraint PK_tbl_ManifestBatch
            primary key,
    CREATIONDATE datetime
        constraint DF_tbl_ManifestBatch_CREATIONDATE default getdate() not null,
    USERNAME     varchar(100)                                          not null
)
go

create table tbl_NETSUITE_ACCOUNTS_MAP
(
    ID                           int identity
        constraint PK_tbl_NETSUITE_ACCOUNTS_MAP
            primary key,
    SETTLEMENT_ACCOUNT_NAME      varchar(50)                                     not null,
    IS_SEND_CHECK_NUMBER         bit                                             not null,
    NETSUITE_ACCOUNTID           bigint                                          not null,
    NETSUITE_ACCOUNT_NAME        varchar(100)                                    not null,
    NETSUITE_ACCOUNT_DESCRIPTION varchar(100)                                    not null,
    CREATED_ON                   datetime
        constraint DF_tbl_tbl_NETSUITE_ACCOUNTS_MAP_CREATED_ON default getdate() not null,
    created_by                   int      default 1                              not null,
    modified_by                  int      default 1                              not null,
    modified_on                  datetime default getdate()
)
go

create table tbl_NETSUITE_INTEGRATION_TRIGGER
(
    ID                int identity,
    IS_QBIMPORT_READY bit not null,
    IS_PAYMENTS_READY bit not null,
    IS_QB_DD2TC_READY bit not null
)
go

create table tbl_NETSUITE_ITEMS_MAP
(
    ID                        int identity
        constraint PK_tbl_NETSUITE_ITEMS_MAP
            primary key,
    SETTLEMENT_ITEM_NAME      varchar(50)                                 not null,
    NETSUITE_ACCOUNTID        bigint                                      not null,
    NETSUITE_ITEMID           bigint                                      not null,
    NETSUITE_ITEM_NAME        varchar(100)                                not null,
    NETSUITE_ITEM_DESCRIPTION varchar(100)                                not null,
    CREATED_ON                datetime
        constraint DF_tbl_NETSUITE_ITEMS_MAP_CREATED_ON default getdate() not null,
    created_by                int      default 1                          not null,
    modified_by               int      default 1                          not null,
    modified_on               datetime default getdate()
)
go

create table tbl_NETSUITE_PAYMENT_METHODS_MAP
(
    ID                        int identity
        constraint PK_tbl_NETSUITE_PAYMENT_METHODS_MAP
            primary key,
    SETTLEMENT_PAYMENT_METHOD varchar(50)                                           not null,
    NETSUITE_PAYMENT_METHOD   varchar(50)                                           not null,
    NETSUITE_PAYMENT_METHODID bigint                                                not null,
    CREATED_ON                datetime
        constraint DF_tbl_NETSUITE_PAYMENT_METHODS_MAP_CREATED_ON default getdate() not null,
    created_by                int      default 1                                    not null,
    modified_by               int      default 1                                    not null,
    modified_on               datetime default getdate()
)
go

create table tbl_NETSUITE_VENDORS_MAP
(
    ID                          int identity
        constraint PK_tbl_NETSUITE_VENDORS_MAP
            primary key,
    SETTLEMENT_NAME             varchar(50)                                 not null,
    NETSUITE_VENDORID           bigint                                      not null,
    NETSUITE_VENDOR_NAME        varchar(100)                                not null,
    NETSUITE_VENDOR_DESCRIPTION varchar(100)                                not null,
    CREATED_ON                  datetime
        constraint DF_tbl_NETSUITE_VENDORS_MAP_CREATED_ON default getdate() not null,
    created_by                  int      default 1                          not null,
    modified_by                 int      default 1                          not null,
    modified_on                 datetime default getdate()
)
go

create table tbl_NEWICLOG
(
    ID           int identity
        constraint PK_tbl_NEWICLOG
            primary key,
    UID          int                                              not null,
    CLIENTID     int                                              not null,
    ICID         int                                              not null,
    RECONCILE    int
        constraint DF_tbl_NEWICLOG_RECONCILE default 0            not null,
    CREATIONDATE datetime
        constraint DF_tbl_NEWICLOG_CREATIONDATE default getdate() not null
)
go

create index IX_tbl_newiclog_cliid_reconcile
    on tbl_NEWICLOG (CLIENTID, RECONCILE)
    with (fillfactor = 90)
go

create index IX_tbl_NEWICLOG_reconcile_incl1
    on tbl_NEWICLOG (RECONCILE) include (ID, UID, CLIENTID, ICID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_NEWICLOG_cliid_rcncl_incl_1
    on tbl_NEWICLOG (CLIENTID, RECONCILE) include (ID, UID, ICID, CREATIONDATE)
    with (fillfactor = 90)
go

create table tbl_PAPERLESS_CATEGORYS
(
    ID           int identity
        constraint PK_tbl_PAPERLESS_CATEGORYS
            primary key,
    ACTIVE       int
        constraint DF_tbl_PAPERLESS_CATEGORYS_ACTIVE default 1               not null,
    CREATIONDATE datetime
        constraint DF_tbl_PAPERLESS_CATEGORYS_CREATIONDATE default getdate() not null,
    CATEGORY     varchar(200)                                                not null
)
go

create table tbl_MASTER_PAPERLESS
(
    ID             int identity
        constraint PK_tbl_MASTER_PAPERLESS
            primary key,
    PAGECOUNT      int
        constraint DF_tbl_MASTER_PAPERLESS_PAGECOUNT_1 default 0          not null,
    CATEGORYID     int                                                    not null
        constraint FK_tbl_MASTER_PAPERLESS_tbl_PAPERLESS_CATEGORYS
            references tbl_PAPERLESS_CATEGORYS
            on update cascade on delete cascade,
    ACTIVE         int
        constraint DF_tbl_MASTER_PAPERLESS_ACTIVE default 1               not null,
    blnPREV        int
        constraint DF_tbl_MASTER_PAPERLESS_blnPREV_1 default 0            not null,
    blnNEXT        int
        constraint DF_tbl_MASTER_PAPERLESS_blnNEXT_1 default 0            not null,
    blnSUBMIT      int
        constraint DF_tbl_MASTER_PAPERLESS_blnSUBMIT_1 default 0          not null,
    HAS_RS1        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_RS1_1 default (-1)         not null,
    RS1_X          int
        constraint DF_tbl_MASTER_PAPERLESS_RS1_X_1 default 0              not null,
    RS1_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_RS1_Y default 0                not null,
    HAS_RS2        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_RS2_1 default (-1)         not null,
    RS2_X          int
        constraint DF_tbl_MASTER_PAPERLESS_RS2_X default 0                not null,
    RS2_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_RS2_Y default 0                not null,
    HAS_RS3        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_RS3 default (-1)           not null,
    RS3_X          int
        constraint DF_tbl_MASTER_PAPERLESS_RS3_X default 0                not null,
    RS3_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_RS3_Y default 0                not null,
    HAS_RS4        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_RS4 default (-1)           not null,
    RS4_X          int
        constraint DF_tbl_MASTER_PAPERLESS_RS4_X default 0                not null,
    RS4_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_RS4_Y default 0                not null,
    HAS_RS5        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_RS5 default (-1)           not null,
    RS5_X          int
        constraint DF_tbl_MASTER_PAPERLESS_RS5_X default 0                not null,
    RS5_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_RS5_Y default 0                not null,
    HAS_CR         int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CR_1 default (-1)          not null,
    CR_X           int
        constraint DF_tbl_MASTER_PAPERLESS_CR_X default 0                 not null,
    CR_Y           int
        constraint DF_tbl_MASTER_PAPERLESS_CR_Y default 0                 not null,
    HAS_CR2        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CR1 default (-1)           not null,
    CR_X2          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_X1 default 0                not null,
    CR_Y2          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_Y1 default 0                not null,
    HAS_CR3        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CR3 default (-1)           not null,
    CR_X3          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_X3 default 0                not null,
    CR_Y3          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_Y3 default 0                not null,
    HAS_CR4        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CR4 default (-1)           not null,
    CR_X4          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_X4 default 0                not null,
    CR_Y4          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_Y4 default 0                not null,
    HAS_CR5        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CR5 default (-1)           not null,
    CR_X5          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_X5 default 0                not null,
    CR_Y5          int
        constraint DF_tbl_MASTER_PAPERLESS_CR_Y5 default 0                not null,
    HAS_CI1        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CI1_1 default (-1)         not null,
    CI1_X          int
        constraint DF_tbl_MASTER_PAPERLESS_CI1_X default 0                not null,
    CI1_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_CI1_Y default 0                not null,
    HAS_CI2        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CI2_1 default (-1)         not null,
    CI2_X          int
        constraint DF_tbl_MASTER_PAPERLESS_CI2_X default 0                not null,
    CI2_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_CI2_Y default 0                not null,
    HAS_CI3        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CI3_1 default (-1)         not null,
    CI3_X          int
        constraint DF_tbl_MASTER_PAPERLESS_CI3_X default 0                not null,
    CI3_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_CI3_Y default 0                not null,
    HAS_CI4        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CI4_1 default (-1)         not null,
    CI4_X          int
        constraint DF_tbl_MASTER_PAPERLESS_CI4_X default 0                not null,
    CI4_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_CI4_Y default 0                not null,
    HAS_CI5        int
        constraint DF_tbl_MASTER_PAPERLESS_HAS_CI5_1 default (-1)         not null,
    CI5_X          int
        constraint DF_tbl_MASTER_PAPERLESS_CI5_X default 0                not null,
    CI5_Y          int
        constraint DF_tbl_MASTER_PAPERLESS_CI5_Y default 0                not null,
    CREATIONDATE   datetime
        constraint DF_tbl_MASTER_PAPERLESS_CREATIONDATE default getdate() not null,
    MASTERDOCUMENT varchar(200)                                           not null,
    CLIENTDOCUMENT varchar(200)                                           not null,
    DOCFILE        varchar(500)                                           not null,
    MASTERPAGENAME varchar(100),
    XML            varchar(100),
    DOC            image,
    DOCXML         image
)
go

create table tbl_ESIGNDOCUMENTS
(
    ID           int identity
        constraint PK_tbl_ESIGNDOCUMENTS
            primary key
                with (fillfactor = 80),
    EID          int                                                    not null
        constraint FK_tbl_ESIGNDOCUMENTS_tbl_ESIGNENROLLMENT
            references tbl_ESIGNENROLLMENT
            on update cascade on delete cascade,
    MPID         int                                                    not null
        constraint FK_tbl_ESIGNDOCUMENTS_tbl_MASTER_PAPERLESS
            references tbl_MASTER_PAPERLESS,
    STATUS       int
        constraint DF_tbl_ESIGNDOCUMENTS_STATUS_1 default 0             not null,
    CLIENTID     int                                                    not null
        constraint FK_tbl_ESIGNDOCUMENTS_tbl_CLIENTS
            references tbl_CLIENTS,
    CREATIONDATE datetime
        constraint DF_tbl_ESIGNDOCUMENTS_CREATIONDATE default getdate() not null,
    IMAGEPATH    varchar(200)                                           not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Online Enrollment, 1=E-Signed', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ESIGNDOCUMENTS', 'COLUMN', 'STATUS'
go

create table tbl_PAPERLESS_CLIENTS
(
    ID           int identity
        constraint PK_tbl_PAPERLESS_CLIENTS
            primary key,
    CLIENTID     int                                                       not null,
    MPID         int                                                       not null
        constraint FK_tbl_PAPERLESS_CLIENTS_tbl_MASTER_PAPERLESS
            references tbl_MASTER_PAPERLESS
            on update cascade on delete cascade,
    DOCSTATUS    int
        constraint DF_tbl_PAPERLESS_CLIENTS_DOCSTATUS default 0            not null,
    ACTIVE       int
        constraint DF_tbl_PAPERLESS_CLIENTS_ACTIVE default 1               not null,
    UID          int                                                       not null,
    CREATIONDATE datetime
        constraint DF_tbl_PAPERLESS_CLIENTS_CREATIONDATE default getdate() not null,
    MODIFYDATE   datetime
        constraint DF_tbl_PAPERLESS_CLIENTS_MODIFYDATE default getdate()   not null
)
go

create table tbl_PAYINTERVAL
(
    ID    int         not null
        constraint PK_tbl_PAYINTERVAL
            primary key
                with (fillfactor = 90),
    DESCR varchar(50) not null
)
go

create table tbl_PAYMENTS
(
    ID           int identity
        constraint PK_tbl_Payments
            primary key,
    IMPORT       int
        constraint DF_tbl_PAYMENTS_IMPORT default 0               not null,
    UID          int                                              not null,
    CLIENTID     int                                              not null,
    INVOICEID    int                                              not null,
    BANKID       int                                              not null,
    CREATIONDATE datetime
        constraint DF_tbl_Payments_CREATIONDATE default getdate() not null,
    PAYMENTDATE  datetime                                         not null,
    AMT          money                                            not null
)
go

create index IX_PAYMENTS_invid
    on tbl_PAYMENTS (INVOICEID)
    with (fillfactor = 90)
go

create index IX_tbl_PAYMENTS_impt_amt
    on tbl_PAYMENTS (IMPORT, AMT)
    with (fillfactor = 90)
go

grant insert on tbl_PAYMENTS to arus
go

grant delete, insert, select, update on tbl_PAYMENTS to receivablesmgr_uat
go

create table tbl_PAYPERIODS
(
    PAYPERIOD int      not null
        constraint PK_tbl_PAYPERIODS
            primary key
                with (fillfactor = 80),
    STARTING  datetime not null,
    ENDING    datetime not null
)
go

create table tbl_PENDING_TRANSACTIONS
(
    ID                int identity
        constraint PK_tbl_PENDING_TRANSACTIONS
            primary key
                with (fillfactor = 90),
    TYPE              int                                                     not null,
    USED              int
        constraint DF_tbl_PENDING_TRANSACTIONS_USED default 0                 not null,
    SUSPEND           int
        constraint DF_tbl_PENDING_TRANSACTIONS_SUSPEND default 0              not null,
    UID               int                                                     not null,
    CLIENTID          int                                                     not null,
    ICID              int                                                     not null,
    ROLLUPID          int                                                     not null,
    MASTERDEDUCTIONID int                                                     not null,
    PAYPERIOD         int,
    IMPORTDETAILID    int,
    CREATIONDATE      datetime
        constraint DF_tbl_PENDING_TRANSACTIONS_CREATIONDATE default getdate() not null,
    AMT               money                                                   not null,
    DESCR             varchar(100)                                            not null
)
go

create table tbl_ProcessingStatus
(
    Id     int          not null
        primary key,
    Status nvarchar(50) not null
)
go

create table tbl_INVOICES
(
    ID             int identity (13351, 1)
        constraint PK_tbl_INVOICES
            primary key
                with (fillfactor = 90),
    NEW            int
        constraint DF_tbl_INVOICES_NEW_1 default 0             not null,
    FUNDING        int
        constraint DF_tbl_INVOICES_FUNDING_1 default 0         not null,
    TYPE           int                                         not null,
    CLIENTID       int                                         not null,
    PAYPERIOD      int                                         not null,
    BANKID         int                                         not null,
    UID            int                                         not null,
    CHECK_DATE     datetime                                    not null,
    PERIODENDING   datetime                                    not null,
    CREATIONDATE   datetime
        constraint DF_tbl_INVOICES_timestamp default getdate() not null,
    FUNDINGDATE    datetime,
    FUNDINGAMT     money,
    PENDINGAMT     money,
    ManifestStatus int default 1                               not null
        constraint FK_INVOICES_ManifestStatus
            references tbl_ProcessingStatus
)
go

exec sp_addextendedproperty 'MS_Description', '0=Not In Funding, 1=In Funding', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_INVOICES', 'COLUMN', 'NEW'
go

create table tbl_INVOICES_HISTORY
(
    ID                  int                                              not null
        constraint PK_tbl_INVOICES_HISTORY
            primary key
                with (fillfactor = 90),
    PP                  int
        constraint DF_tbl_INVOICES_HISTORY_PP_1 default 0                not null,
    NEW                 int                                              not null,
    FUNDING             int
        constraint DF_tbl_INVOICES_HISTORY_FUNDING default 0             not null,
    TYPE                int                                              not null,
    CLIENTID            int                                              not null,
    PAYPERIOD           int                                              not null,
    IMPORTED            int
        constraint DF_tbl_INVOICES_HISTORY_IMPORTED default 0            not null,
    BANKID              int                                              not null,
    UID                 int                                              not null,
    PRINTED             int
        constraint DF_tbl_INVOICES_HISTORY_PRINTED default 0             not null,
    CHECK_DATE          datetime                                         not null,
    PERIODENDING        datetime                                         not null,
    CREATIONDATE        datetime                                         not null,
    FUNDINGDATE         datetime,
    IMPORTSTART         datetime,
    IMPORTEND           datetime,
    FUNDINGAMT          money,
    PENDINGAMT          money,
    ManifestStatus      int default 1                                    not null
        constraint FK_INVOICES_HISTORY_ManifestStatus
            references tbl_ProcessingStatus,
    void                int
        constraint DF_tbl_INVOICES_HISTORY_VOID default 0                not null,
    void_by             int,
    void_comment        nvarchar(500),
    void_date           datetime2,
    void_reason         nvarchar(50),
    insurance_processed bit
        constraint DF_tbl_invoices_history_insurance_processed default 0 not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_INVOICES_HISTORY', 'COLUMN',
     'PP'
go

exec sp_addextendedproperty 'MS_Description', '0=Not In Funding, 1=In Funding', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_INVOICES_HISTORY', 'COLUMN', 'NEW'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_INVOICES_HISTORY', 'COLUMN',
     'IMPORTED'
go

exec sp_addextendedproperty 'MS_Description', '0=Not Printed, 1=Printed', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_INVOICES_HISTORY', 'COLUMN', 'PRINTED'
go

create index IX_tbl_INVOICES_HISTORY_PP_incl_ID
    on tbl_INVOICES_HISTORY (PP) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_fndng_cliid_crdt_incl1
    on tbl_INVOICES_HISTORY (FUNDING, CLIENTID, CREATIONDATE) include (ID, BANKID, UID, FUNDINGAMT)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_clidid_crdate_chkdate_incl1
    on tbl_INVOICES_HISTORY (CLIENTID, CREATIONDATE, CHECK_DATE) include (ID, PP, TYPE, IMPORTED, UID, IMPORTSTART,
                                                                          IMPORTEND, void, void_by, void_comment,
                                                                          void_date, void_reason)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_new
    on tbl_INVOICES_HISTORY (NEW)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_chkdt
    on tbl_INVOICES_HISTORY (CHECK_DATE)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_cliid_incl1
    on tbl_INVOICES_HISTORY (CLIENTID) include (ID, TYPE, PAYPERIOD)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_type_imprtd_incl1
    on tbl_INVOICES_HISTORY (TYPE, IMPORTED) include (ID, CLIENTID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_imprtd_type_incl1
    on tbl_INVOICES_HISTORY (IMPORTED, TYPE) include (ID, CLIENTID, CHECK_DATE)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_void_voiddt_incl1
    on tbl_INVOICES_HISTORY (void, void_date) include (ID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_new_cliid_type_incl_id_chkdt
    on tbl_INVOICES_HISTORY (NEW, CLIENTID, TYPE) include (ID, CHECK_DATE)
    with (fillfactor = 90)
go

create index IX_tbl_INVOICES_HISTORY_chkdt_incl_1
    on tbl_INVOICES_HISTORY (CHECK_DATE) include (ID, CLIENTID, PAYPERIOD, BANKID, UID, PERIODENDING, CREATIONDATE)
    with (fillfactor = 90)
go

create table tbl_INVOICE_ITEMS
(
    ID        int identity
        constraint PK_tbl_INVOICE_ITEMS
            primary key
                with (fillfactor = 90),
    INVOICEID int          not null
        constraint FK_tbl_INVOICE_ITEMS_tbl_INVOICES
            references tbl_INVOICES
            on update cascade on delete cascade,
    AMT       money        not null,
    HEADING   varchar(50)  not null,
    DESCR     varchar(255) not null
)
go

create index IX_Invoice_Items_InvoiceID
    on tbl_INVOICE_ITEMS (INVOICEID)
go

create index IX_tbl_INVOICE_ITEMS_invid_incl1
    on tbl_INVOICE_ITEMS (INVOICEID) include (AMT, HEADING, DESCR)
    with (fillfactor = 90)
go

create table tbl_INVOICE_ITEMS_HISTORY
(
    ID        int          not null
        constraint PK_tbl_INVOICE_ITEMS_HISTORY
            primary key
                with (fillfactor = 90),
    INVOICEID int          not null
        constraint FK_tbl_INVOICE_ITEMS_HISTORY_tbl_INVOICES_HISTORY
            references tbl_INVOICES_HISTORY
            on update cascade on delete cascade,
    AMT       money        not null,
    HEADING   varchar(50)  not null,
    DESCR     varchar(255) not null
)
go

create index IX_tbl_INVOICE_ITEMS_HISTORY_invid_desc_incl_amt
    on tbl_INVOICE_ITEMS_HISTORY (INVOICEID, DESCR) include (AMT)
    with (fillfactor = 90)
go

create index IX_tbl_invoice_its_history_invid_heading_incl_1
    on tbl_INVOICE_ITEMS_HISTORY (INVOICEID, HEADING) include (ID, AMT, DESCR)
    with (fillfactor = 90)
go

create unique index IX_ProcessingStatus_Status
    on tbl_ProcessingStatus (Status)
go

create table tbl_ProformaClientOrders
(
    ID           int identity
        constraint PK_tbl_ProformaClientOrders
            primary key,
    POID         int                                                          not null,
    CLIENTID     int                                                          not null,
    CREATIONDATE datetime
        constraint DF_tbl_ProformaClientOrders_CREATIONDATE default getdate() not null,
    NEWORDERID   varchar(100),
    PROFNO       varchar(100),
    SERVICENO    varchar(100),
    COUNTRY      varchar(100),
    STATE        varchar(100),
    COUNTY       varchar(100),
    CITY         varchar(100),
    ZIP          varchar(100),
    STAGE        varchar(100),
    ISMULTILOC   varchar(100),
    ALIASID      varchar(100),
    INSTRUCT     varchar(100),
    XMLNS        varchar(100)
)
go

create table tbl_ProformaClientServices
(
    ID           int identity
        constraint PK_tbl_ProformaClientServices
            primary key,
    PSID         int                                                            not null,
    CLIENTID     int                                                            not null,
    CREATIONDATE datetime
        constraint DF_tbl_ProformaClientServices_CREATIONDATE default getdate() not null,
    SERVICENO    varchar(100),
    USESCORE     varchar(100),
    ISPACKAGE    varchar(100),
    XMLNS        varchar(100)
)
go

create table tbl_ProformaOrders
(
    ID           int identity
        constraint PK_tbl_ProformaOrders
            primary key,
    DISTID       int                                                    not null,
    CREATIONDATE datetime
        constraint DF_tbl_ProformaOrders_CREATIONDATE default getdate() not null,
    OORDER       varchar(100)                                           not null,
    DESCRIPTION  varchar(100)                                           not null,
    ORDERXML     varchar(500)                                           not null
)
go

create table tbl_ProformaServices
(
    ID           int identity
        constraint PK_tbl_ProformaServices
            primary key,
    DISTID       int                                                      not null,
    CREATIONDATE datetime
        constraint DF_tbl_ProformaServices_CREATIONDATE default getdate() not null,
    SERVICE      varchar(100)                                             not null,
    DESCRIPTION  varchar(100)                                             not null,
    SERVICEXML   varchar(500)                                             not null
)
go

create table tbl_QBImport
(
    ID           int identity
        constraint PK_tbl_QBImport
            primary key,
    IMPORT       int
        constraint DF_tbl_QBImport_IMPORT default 0               not null,
    IMPORTDATE   datetime,
    CREATIONDATE datetime
        constraint DF_tbl_QBImport_CREATIONDATE default getdate() not null,
    QBLINE       varchar(1000)                                    not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_QBImport', 'COLUMN',
     'IMPORT'
go

create index _dta_index_tbl_QBImport_6_1824933773__K2
    on tbl_QBImport (IMPORT)
go

create index IX_tbl_QBImport_crdt
    on tbl_QBImport (CREATIONDATE)
    with (fillfactor = 90)
go

create table tbl_ROLLUPS
(
    ID                           int identity
        constraint PK_tbl_ROLLUPS
            primary key
                with (fillfactor = 90),
    AUTOTERM                     int
        constraint DF_tbl_ROLLUPS_AUTOTERM_1 default 0                     not null,
    UID                          int                                       not null,
    EC1099                       int
        constraint DF_tbl_ROLLUPS_EC1099 default 0                         not null,
    EQXID                        int
        constraint DF_tbl_ROLLUPS_EQXID default 0                          not null,
    CHECKQUE                     int
        constraint DF_tbl_ROLLUPS_CHECKQUE default 0                       not null,
    AUDIT                        int
        constraint DF_tbl_ROLLUPS_AUDIT default 0                          not null,
    STATUS                       int                                       not null,
    CLIENTID                     int                                       not null,
    DIRECTDEPOSIT                int                                       not null,
    DDTYPE                       int
        constraint DF_tbl_ROLLUPS_DDTYPE_1 default 0                       not null,
    ONTC                         int
        constraint DF_tbl_ROLLUPS_ONTC_1 default 0                         not null,
    ONBlue                       int
        constraint DF_tbl_ROLLUPS_ONBlue default 0                         not null,
    tGUID                        uniqueidentifier
        constraint DF_tbl_ROLLUPS_tGUID default newid()                    not null,
    MODIFYDATE                   datetime
        constraint DF_tbl_ROLLUPS_MODIFYDATE_1 default getdate()           not null,
    CREATIONDATE                 datetime
        constraint DF_tbl_ROLLUPS_CREATIONDATE default getdate()           not null,
    OWNER                        varchar(50)                               not null,
    OWNER_SSN                    varchar(100)
        constraint DF_tbl_ROLLUPS_OWNER_SSN_1 default '0'                  not null,
    CONTACTPERSON                varchar(50)                               not null,
    HOMEPHONE                    varchar(50),
    DBACERT                      int                                       not null,
    TCAccount                    varchar(50),
    BlueCustID                   varchar(50),
    BlueCardID                   varchar(50),
    ROUTINGNUM                   varchar(50),
    ACCOUNTNUM                   varchar(50),
    TAXID                        varchar(100)                              not null,
    NAME                         varchar(50)                               not null,
    ADDRESS1                     varchar(50)                               not null,
    ADDRESS2                     varchar(50),
    CITY                         varchar(50)                               not null,
    STATE                        varchar(50)                               not null,
    BASED                        varchar(50)                               not null,
    ZIP                          varchar(50)                               not null,
    WORKNUM                      varchar(50)                               not null,
    WORKEXT                      varchar(50),
    Country                      varchar(50),
    BusinessType                 varchar(50),
    BusinessName2                varchar(100),
    BusinessLLCTaxClassification varchar(50),
    BusinessTypeOther            varchar(100),
    auto_master_sent             int
        constraint df_tbl_rollups_auto_master_sent default 0               not null,
    partnerBusinessId            uniqueidentifier
        constraint df_tbl_rollups_partnerpartnerBusinessId default newid() not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=Paper, 1=Electronic', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ROLLUPS',
     'COLUMN', 'EC1099'
go

exec sp_addextendedproperty 'MS_Description', '0=Nothing, 1=Checking, 2=Savings', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ROLLUPS', 'COLUMN', 'DDTYPE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Sent', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ROLLUPS', 'COLUMN',
     'ONTC'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Sent', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ROLLUPS', 'COLUMN',
     'ONBlue'
go

create index _dta_index_tbl_ROLLUPS_10_1535798141__K1_K20
    on tbl_ROLLUPS (ID, HOMEPHONE)
go

create index _dta_index_tbl_ROLLUPS_6_1535798141__K1_4_5_6_18_27_28
    on tbl_ROLLUPS (ID) include (EC1099, EQXID, CHECKQUE, OWNER_SSN, TAXID, NAME)
go

create index _dta_index_tbl_ROLLUPS_6_1535798141__K1_K18
    on tbl_ROLLUPS (ID, OWNER_SSN)
go

create index IX_tbl_rollups_cliid_taxid_crdate
    on tbl_ROLLUPS (CLIENTID, TAXID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_blcustid
    on tbl_ROLLUPS (BlueCustID)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_taxid_name_incl1
    on tbl_ROLLUPS (TAXID, NAME) include (ID, STATUS, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_dd_routnum_acctnum
    on tbl_ROLLUPS (DIRECTDEPOSIT, ROUTINGNUM, ACCOUNTNUM)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_status_cliid_incl1
    on tbl_ROLLUPS (STATUS, CLIENTID) include (ID, AUDIT, CREATIONDATE, NAME)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_ownssn_cliid
    on tbl_ROLLUPS (OWNER_SSN, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_dd_incl1
    on tbl_ROLLUPS (DIRECTDEPOSIT) include (ID, tGUID, BlueCustID, BlueCardID)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_name
    on tbl_ROLLUPS (NAME)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_dd_incl2
    on tbl_ROLLUPS (DIRECTDEPOSIT) include (ID, tGUID, ROUTINGNUM, ACCOUNTNUM)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_cliid_autmstsnt_incl_id
    on tbl_ROLLUPS (CLIENTID, auto_master_sent) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_dd_incl3
    on tbl_ROLLUPS (DIRECTDEPOSIT) include (ID, tGUID, ROUTINGNUM, ACCOUNTNUM, BlueCustID, BlueCardID)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_cliid_incl_ownrssn
    on tbl_ROLLUPS (CLIENTID) include (OWNER_SSN)
    with (fillfactor = 90)
go

create index IX_tbl_ROLLUPS_cliid_incl1
    on tbl_ROLLUPS (CLIENTID) include (ID, OWNER_SSN, TAXID, NAME, ADDRESS1, ADDRESS2, CITY, STATE, ZIP, Country)
    with (fillfactor = 90)
go

create table tbl_ROLLUPS_HISTORY
(
    IDID                         int identity
        constraint PK_tbl_ROLLUPS_HISTORY
            primary key
                with (fillfactor = 90),
    MODDATE                      datetime
        constraint DF_tbl_ROLLUPS_HISTORY_MODDATE default getdate() not null,
    ID                           int                                not null,
    UID                          int                                not null,
    EC1099                       int
        constraint DF_tbl_ROLLUPS_HISTORY_EC1099 default 0          not null,
    EQXID                        int                                not null,
    CHECKQUE                     int                                not null,
    AUDIT                        int                                not null,
    STATUS                       int                                not null,
    CLIENTID                     int                                not null,
    DIRECTDEPOSIT                int                                not null,
    DDTYPE                       int
        constraint DF_tbl_ROLLUPS_HISTORY_DDTYPE_1 default 0        not null,
    ONTC                         int
        constraint DF_tbl_ROLLUPS_HISTORY_ONTC default 0            not null,
    CREATIONDATE                 datetime                           not null,
    OWNER                        varchar(50)                        not null,
    OWNER_SSN                    varchar(100)
        constraint DF_tbl_ROLLUPS_HISTORY_OWNER_SSN default '0'     not null,
    CONTACTPERSON                varchar(50)                        not null,
    HOMEPHONE                    varchar(50),
    DBACERT                      int                                not null,
    TCAccount                    varchar(50),
    ROUTINGNUM                   varchar(50),
    ACCOUNTNUM                   varchar(50),
    TAXID                        varchar(100)                       not null,
    NAME                         varchar(50)                        not null,
    ADDRESS1                     varchar(50)                        not null,
    ADDRESS2                     varchar(50),
    CITY                         varchar(50)                        not null,
    STATE                        varchar(50)                        not null,
    BASED                        varchar(50)                        not null,
    ZIP                          varchar(50)                        not null,
    WORKNUM                      varchar(50)                        not null,
    WORKEXT                      varchar(50),
    AUTOTERM                     int,
    ONBlue                       int,
    tGUID                        uniqueidentifier,
    MODIFYDATE                   datetime,
    BlueCustID                   varchar(50),
    BlueCardID                   varchar(50),
    Country                      varchar(50),
    BusinessType                 varchar(50),
    BusinessName2                varchar(100),
    BusinessLLCTaxClassification varchar(50),
    BusinessTypeOther            varchar(100)
)
go

exec sp_addextendedproperty 'MS_Description', '0=Paper, 1=Electronic', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ROLLUPS_HISTORY',
     'COLUMN', 'EC1099'
go

exec sp_addextendedproperty 'MS_Description', '0=Nothing, 1=Checking, 2=Savings', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ROLLUPS_HISTORY', 'COLUMN', 'DDTYPE'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=Sent', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ROLLUPS_HISTORY',
     'COLUMN', 'ONTC'
go

create table tbl_ReDeposit
(
    ID                  int identity
        constraint PK_tbl_ReDeposit
            primary key
                with (fillfactor = 80),
    RefID               int                                          not null
        constraint FK_tbl_ReDeposit_tbl_CHECKS_HISTORY
            references tbl_CHECKS_HISTORY,
    AccountingUID       int                                          not null,
    AccountMangerUID    int,
    GeneralJournal      int
        constraint DF_tbl_ReDeposit_GeneralJournal default 0         not null,
    ReDeposit           int
        constraint DF_tbl_ReDeposit_ReDeposit default 0              not null,
    CreationDate        datetime
        constraint DF_tbl_ReDeposit_CREATIONDATE_1 default getdate() not null,
    GeneralJournal_Date datetime,
    ReDepositDate       datetime,
    Notes               varchar(100)                                 not null,
    DD                  int                                          not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ReDeposit', 'COLUMN',
     'GeneralJournal'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ReDeposit', 'COLUMN',
     'ReDeposit'
go

exec sp_addextendedproperty 'MS_Description', '-1=Errors, 1=Direct Deposit, 3=Blue Elite', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_ReDeposit', 'COLUMN', 'DD'
go

create index IX_tbl_ReDeposit_redep
    on tbl_ReDeposit (ReDeposit)
    with (fillfactor = 90)
go

create index IX_tbl_ReDeposit_refid_incl_id_redep
    on tbl_ReDeposit (RefID) include (ID, ReDeposit)
    with (fillfactor = 90)
go

create index IX_tbl_ReDeposit_genjrn_incl1
    on tbl_ReDeposit (GeneralJournal) include (ID, RefID, Notes, DD)
    with (fillfactor = 90)
go

create table tbl_ReDeposit_Deleted
(
    ID                  int          not null,
    RefID               int          not null,
    AccountingUID       int          not null,
    AccountMangerUID    int,
    GeneralJournal      int          not null,
    ReDeposit           int          not null,
    CreationDate        datetime     not null,
    DeleteDate          datetime     not null,
    GeneralJournal_Date datetime,
    ReDepositDate       datetime,
    Notes               varchar(100) not null,
    DD                  int          not null
)
go

create table tbl_SEARCH
(
    ID           int identity
        constraint PK_tbl_SEARCH
            primary key
                with (fillfactor = 90),
    TYPE         int                                            not null,
    UID          int                                            not null,
    CREATIONDATE datetime
        constraint DF_tbl_SEARCH_CREATIONDATE default getdate() not null,
    SEARCH1      varchar(50)                                    not null,
    SEARCH2      varchar(50)                                    not null,
    SEARCH3      varchar(50)                                    not null
)
go

create table tbl_SETTLEMENT_SOURCE_TYPE
(
    Id                     int identity
        constraint PK_tbl_SETTLEMENT_SOURCE_TYPE
            primary key
                with (fillfactor = 90),
    Settlement_Guid        uniqueidentifier,
    Settlement_Source_Type int
)
go

create index IX_tbl_stm_src_type_stmguid
    on tbl_SETTLEMENT_SOURCE_TYPE (Settlement_Guid)
    with (fillfactor = 90)
go

create table tbl_SIGNATURE
(
    ID           int identity
        constraint PK_tbl_SIGNATURE
            primary key
                with (fillfactor = 90),
    ACTIVE       int
        constraint DF_tbl_SIGNATURE_ACTIVE default 1               not null,
    CREATIONDATE datetime
        constraint DF_tbl_SIGNATURE_CREATIONDATE default getdate() not null,
    SIGNATURE    varchar(50)                                       not null,
    REPORT       varchar(50)                                       not null,
    VENDER       varchar(50)                                       not null
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_SIGNATURE', 'COLUMN',
     'ACTIVE'
go

create table tbl_SSUSERS_EID
(
    ID           int identity
        constraint PK_tbl_SSUSERS_EID
            primary key,
    ACTIVE       int
        constraint DF_tbl_SSUSERS_EID_ACTIVE default 1               not null,
    SSUSER       int                                                 not null
        constraint FK_tbl_SSUSERS_EID_tbl_ESIGNICUSERS
            references tbl_ESIGNICUSERS,
    EID          int                                                 not null,
    CREATIONDATE datetime
        constraint DF_tbl_SSUSERS_EID_CREATIONDATE default getdate() not null
)
go

create index _dta_index_tbl_SSUSERS_EID_6_494064946__K2_K3_4
    on tbl_SSUSERS_EID (ACTIVE, SSUSER) include (EID)
go

create index IX_tbl_SSUSERS_EID_ssuser
    on tbl_SSUSERS_EID (SSUSER)
    with (fillfactor = 90)
go

create index IX_tbl_SSUSERS_EID_eid_incl_ssuser
    on tbl_SSUSERS_EID (EID) include (SSUSER)
    with (fillfactor = 90)
go

create table tbl_SSUSERS_ICID
(
    ID           int identity
        constraint PK_tbl_SSUSERS_ICID
            primary key,
    ACTIVE       int
        constraint DF_tbl_SSUSERS_ICID_ACTIVE default 1               not null,
    SSUSER       int                                                  not null
        constraint FK_tbl_SSUSERS_ICID_tbl_ESIGNICUSERS
            references tbl_ESIGNICUSERS,
    ICID         int                                                  not null,
    CREATIONDATE datetime
        constraint DF_tbl_SSUSERS_ICID_CREATIONDATE default getdate() not null
)
go

create index _dta_index_tbl_SSUSERS_ICID_6_414064661__K2_K3_4
    on tbl_SSUSERS_ICID (ACTIVE, SSUSER) include (ICID)
go

create index IX_tbl_SSUSERS_ICID_ssuser
    on tbl_SSUSERS_ICID (SSUSER)
    with (fillfactor = 90)
go

create index IX_tbl_SSUSERS_EID_icid_incl_ssuser
    on tbl_SSUSERS_ICID (ICID) include (SSUSER)
    with (fillfactor = 90)
go

create table tbl_SSUSERS_ICID_BillsIdea
(
    ID           int identity,
    ACTIVE       int      not null,
    SSUSER       int      not null,
    ICID         int      not null,
    CREATIONDATE datetime not null
)
go

create table tbl_SSUSERS_RollUpID
(
    ID           int identity
        constraint PK_tbl_SSUSERS_RollUpID
            primary key,
    ACTIVE       int
        constraint DF_tbl_SSUSERS_RollUpID_ACTIVE default 1               not null,
    SSUSER       int                                                      not null
        constraint FK_tbl_SSUSERS_RollUpID_tbl_ESIGNICUSERS
            references tbl_ESIGNICUSERS,
    RollUpID     int                                                      not null,
    CREATIONDATE datetime
        constraint DF_tbl_SSUSERS_RollUpID_CREATIONDATE default getdate() not null
)
go

create index IX_tbl_SSUSERS_RollUpID_actv_ssuser
    on tbl_SSUSERS_RollUpID (ACTIVE, SSUSER)
    with (fillfactor = 90)
go

create index IX_tbl_SSUSERS_RollUpID_actv_rlupid
    on tbl_SSUSERS_RollUpID (ACTIVE, RollUpID)
    with (fillfactor = 90)
go

create table tbl_SSVendorTracking
(
    ID                int identity
        constraint PK_tbl_SSVendorTracking
            primary key,
    PROCESSREFERENCE  nvarchar(50),
    CLIENTID          int,
    MASTERDEDUCTIONID int,
    CLIENTDEDUCTIONID int,
    ICID              int,
    CONTRACTORCODE    nvarchar(100),
    VENDORREFERENCE   nvarchar(100),
    TARGETAMOUNT      money,
    NUMBEROFPAYMENTS  decimal,
    WEEKLYAMOUNT      money,
    SOURCEFILENAME    nvarchar(1024),
    SOURCEROWNUMBER   int,
    STATUS            int
        constraint DF_tbl_SSVendorTracking_STATUS default 1 not null,
    CREATIONDATE      datetime
        constraint DF_tbl_SSVendorTracking_CREATIONDATE default getdate(),
    LASTUPDATEDATE    datetime
)
go

create index IX_tbl_SSVendorTracking_procref_status_incl1
    on tbl_SSVendorTracking (PROCESSREFERENCE, STATUS) include (MASTERDEDUCTIONID, CONTRACTORCODE, VENDORREFERENCE, WEEKLYAMOUNT)
    with (fillfactor = 90)
go

create table tbl_STAGE_CHECKS
(
    ID                        int identity
        constraint PK_tbl_STAGE_CHECKS
            primary key,
    CHECKID                   int                        not null,
    CHECKDATE                 varchar(50),
    ACCOUNT_NAME              varchar(50),
    NETSUITE_ACCOUNTID        bigint,
    PAYEE_NAME                varchar(100),
    DOCNUM                    varchar(50),
    PAYMENT_METHOD            varchar(50),
    NETSUITE_PAYMENT_METHOD   varchar(50),
    NETSUITE_PAYMENT_METHODID bigint,
    VENDOR_NAME               varchar(100),
    NETSUITE_VENDORID         bigint,
    MEMO                      varchar(100),
    LEGACYSETTLEMENT_BATCH    datetime                   not null,
    PROCESSED_ON              datetime,
    PROCESSING_ERROR          varchar(max),
    PROCESSING_STATUS         varchar(16)                not null,
    RESPONSE                  varchar(max),
    CREATED_BY_APP            varchar(100)               not null,
    created_by                int      default 1         not null,
    created_on                datetime default getdate() not null,
    modified_by               int      default 1         not null,
    modified_by_app           varchar(100),
    modified_on               datetime default getdate()
)
go

create index IX_tbl_STAGE_CHECKS_procstat_cover1
    on tbl_STAGE_CHECKS (PROCESSING_STATUS) include (ID, CHECKDATE, ACCOUNT_NAME, NETSUITE_ACCOUNTID, DOCNUM,
                                                     NETSUITE_PAYMENT_METHODID, VENDOR_NAME, NETSUITE_VENDORID, MEMO,
                                                     LEGACYSETTLEMENT_BATCH)
    with (fillfactor = 90)
go

create index IX_tbl_STAGE_CHECKS_procsdon_incl_id_procsngstts
    on tbl_STAGE_CHECKS (PROCESSED_ON) include (ID, PROCESSING_STATUS)
    with (fillfactor = 90)
go

create table tbl_STAGE_CHECK_ITEMS
(
    ID                     int identity
        constraint PK_tbl_STAGE_CHECK_ITEMS
            primary key,
    STAGE_CHECKID          int                        not null
        constraint FK_tbl_STAGE_CHECK_ITEMS
            references tbl_STAGE_CHECKS
            on delete cascade,
    CHECKID                int                        not null,
    CHECKDATE              varchar(50),
    CLIENTID               int                        not null,
    ITEMNAME               varchar(100)               not null,
    NETSUITE_ITEMID        bigint,
    AMOUNT                 money,
    MEMO                   varchar(100),
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate(),
    invoiceid              int
)
go

create index IX_tbl_STAGE_CHECK_ITEMS_stgchkid
    on tbl_STAGE_CHECK_ITEMS (STAGE_CHECKID)
    with (fillfactor = 90)
go

create index IX_tbl_STAGE_CHECK_ITEMS_stgchkid_incl1
    on tbl_STAGE_CHECK_ITEMS (STAGE_CHECKID) include (ID, CHECKID, CHECKDATE, CLIENTID, ITEMNAME, NETSUITE_ITEMID,
                                                      AMOUNT, MEMO, LEGACYSETTLEMENT_BATCH, PROCESSED_ON,
                                                      PROCESSING_ERROR, PROCESSING_STATUS, RESPONSE, invoiceid)
    with (fillfactor = 90)
go

create table tbl_STAGE_CREDIT_MEMOS
(
    ID                     int identity
        constraint PK_tbl_STAGE_CREDIT_MEMOS
            primary key,
    INVOICEID              int                        not null,
    INVOICEDATE            varchar(50),
    CLIENTID               int                        not null,
    NETSUITE_CUSTOMERID    bigint,
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate()
)
go

create index IX_tbl_STAGE_CREDIT_MEMOS_procstat_incl_1
    on tbl_STAGE_CREDIT_MEMOS (PROCESSING_STATUS) include (ID, INVOICEID, INVOICEDATE, CLIENTID, LEGACYSETTLEMENT_BATCH)
    with (fillfactor = 90)
go

create index IX_tbl_STAGE_CREDIT_MEMOS_procon_incl_id_procngstts
    on tbl_STAGE_CREDIT_MEMOS (PROCESSED_ON) include (ID, PROCESSING_STATUS)
    with (fillfactor = 90)
go

create table tbl_STAGE_CREDIT_MEMO_ITEMS
(
    ID                     int identity
        constraint PK_tbl_STAGE_CREDIT_MEMO_ITEMS
            primary key,
    STAGE_CREDIT_MEMOID    int                        not null
        constraint FK_tbl_STAGE_CREDIT_MEMO_ITEMS
            references tbl_STAGE_CREDIT_MEMOS
            on delete cascade,
    INVOICEID              int                        not null,
    AMOUNT                 money,
    ITEMNAME               varchar(100)               not null,
    NETSUITE_ITEMID        bigint,
    MEMO                   varchar(100),
    PRICE                  money,
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate()
)
go

create index IX_tbl_STAGE_CREDIT_MEMO_ITEMS_stgcrdtmemid
    on tbl_STAGE_CREDIT_MEMO_ITEMS (STAGE_CREDIT_MEMOID)
    with (fillfactor = 90)
go

create table tbl_STAGE_GENERAL_JOURNALS
(
    ID                     int identity
        constraint [PK_tbl_STAGE_GENERAL_JOURNALS ]
            primary key,
    INVOICEID              int                        not null,
    CHECKDATE              varchar(50),
    ITEMNAME               varchar(100)               not null,
    CLIENTID               int                        not null,
    NETSUITE_ENTITYID      bigint,
    NETSUITE_ITEMID        bigint,
    NETSUITE_ACCOUNTID     bigint,
    AMOUNT                 money,
    DOCNUM                 varchar(50),
    MEMO                   varchar(100),
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate()
)
go

create index IX_tbl_stg_genjrn_procstatus_incl1
    on tbl_STAGE_GENERAL_JOURNALS (PROCESSING_STATUS) include (ID, INVOICEID, CHECKDATE, ITEMNAME, CLIENTID, LEGACYSETTLEMENT_BATCH)
    with (fillfactor = 90)
go

create index IX_tbl_STAGE_GENERAL_JOURNALS_prcsdon_procstts_incl_id_amt
    on tbl_STAGE_GENERAL_JOURNALS (PROCESSED_ON, PROCESSING_STATUS) include (ID, AMOUNT)
    with (fillfactor = 90)
go

create table tbl_STAGE_GENERAL_JOURNAL_ITEMS
(
    ID                      int identity
        constraint PK_tbl_STAGE_GENERAL_JOURNAL_ITEMS
            primary key,
    STAGE_GENERAL_JOURNALID int                        not null
        constraint FK_tbl_STAGE_GENERAL_JOURNAL_ITEMS
            references tbl_STAGE_GENERAL_JOURNALS
            on delete cascade,
    INVOICEID               int                        not null,
    CHECKDATE               varchar(50),
    CLIENTID                int                        not null,
    NETSUITE_ENTITYID       bigint,
    ITEMNAME                varchar(100)               not null,
    NETSUITE_ITEMID         bigint,
    NETSUITE_ACCOUNTID      bigint,
    AMOUNT                  money,
    MEMO                    varchar(100),
    LEGACYSETTLEMENT_BATCH  datetime                   not null,
    PROCESSED_ON            datetime,
    PROCESSING_ERROR        varchar(max),
    PROCESSING_STATUS       varchar(16)                not null,
    RESPONSE                varchar(max),
    CREATED_BY_APP          varchar(100)               not null,
    created_by              int      default 1         not null,
    created_on              datetime default getdate() not null,
    modified_by             int      default 1         not null,
    modified_by_app         varchar(100),
    modified_on             datetime default getdate()
)
go

create table tbl_STAGE_INVOICES
(
    ID                     int identity
        constraint PK_tbl_STAGE_INVOICES
            primary key,
    INVOICEID              int                        not null,
    INVOICEDATE            varchar(50),
    CLIENTID               int                        not null,
    NETSUITE_CUSTOMERID    bigint,
    AMOUNT                 money,
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate()
)
go

create index IX_tbl_STAGE_INVOICES_procstat_incl_1
    on tbl_STAGE_INVOICES (PROCESSING_STATUS) include (ID, INVOICEID, INVOICEDATE, CLIENTID, AMOUNT, LEGACYSETTLEMENT_BATCH)
    with (fillfactor = 90)
go

create index IX_tbl_STAGE_INVOICES_procon_procstts_incl_id_amt
    on tbl_STAGE_INVOICES (PROCESSED_ON, PROCESSING_STATUS) include (ID, AMOUNT)
    with (fillfactor = 90)
go

create table tbl_STAGE_INVOICE_ADJUSTMENTS
(
    ID                     int identity
        constraint PK_tbl_STAGE_INVOICE_ADJUSTMENTS
            primary key,
    INVOICEID              int          not null,
    OLD_INVOICEID          int          not null,
    INVOICEDATE            varchar(50),
    CLIENTID               int          not null,
    NETSUITE_CUSTOMERID    bigint,
    AMOUNT                 money,
    LEGACYSETTLEMENT_BATCH datetime     not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)  not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100) not null
)
go

create table tbl_STAGE_INVOICE_ADJUSTMENT_ITEMS
(
    ID                         int identity
        constraint PK_tbl_STAGE_INVOICE__ADJUSTMENT_ITEMS
            primary key,
    STAGE_INVOICE_ADJUSTMENTID int          not null
        constraint FK_tbl_STAGE_INVOICE_ADJUSTMENT_ITEMS
            references tbl_STAGE_INVOICE_ADJUSTMENTS
            on delete cascade,
    INVOICEID                  int          not null,
    AMOUNT                     money,
    ITEMNAME                   varchar(100) not null,
    NETSUITE_ITEMID            bigint,
    MEMO                       varchar(100),
    PRICE                      money,
    LEGACYSETTLEMENT_BATCH     datetime     not null,
    PROCESSED_ON               datetime,
    PROCESSING_ERROR           varchar(max),
    PROCESSING_STATUS          varchar(16)  not null,
    RESPONSE                   varchar(max),
    CREATED_BY_APP             varchar(100) not null
)
go

create table tbl_STAGE_INVOICE_ITEMS
(
    ID                     int identity
        constraint PK_tbl_STAGE_INVOICE_ITEMS
            primary key,
    STAGE_INVOICEID        int                        not null
        constraint FK_tbl_STAGE_INVOICE_ITEMS
            references tbl_STAGE_INVOICES
            on delete cascade,
    INVOICEID              int                        not null,
    AMOUNT                 money,
    ITEMNAME               varchar(100)               not null,
    NETSUITE_ITEMID        bigint,
    MEMO                   varchar(100),
    PRICE                  money,
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate()
)
go

create index IX_tbl_STAGE_INVOICE_ITEMS_stg_invid
    on tbl_STAGE_INVOICE_ITEMS (STAGE_INVOICEID)
    with (fillfactor = 90)
go

create table tbl_STAGE_PAYMENTS
(
    ID                     int identity
        constraint PK_tbl_STAGE_PAYMENTS
            primary key,
    PAYMENTID              int                        not null,
    PAYMENTDATE            varchar(50),
    ACCOUNT_NAME           varchar(50)                not null,
    NETSUITE_ACCOUNTID     bigint,
    NETSUITE_CUSTOMERID    bigint                     not null,
    AMOUNT                 money,
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate()
)
go

create index IX_tbl_STAGE_PAYMENTS_procon_procstat_incl_id_amt
    on tbl_STAGE_PAYMENTS (PROCESSED_ON, PROCESSING_STATUS) include (ID, AMOUNT)
    with (fillfactor = 90)
go

create table tbl_STAGE_PAYMENT_ITEMS
(
    ID                     int identity
        constraint PK_tbl_STAGE_PAYMENT_ITEMS
            primary key,
    STAGE_PAYMENTID        int                        not null
        constraint FK_tbl_STAGE_PAYMENT_ITEMS
            references tbl_STAGE_PAYMENTS
            on delete cascade,
    PAYMENTID              int                        not null,
    PAYMENTDATE            varchar(50),
    ACCOUNT_NAME           varchar(50)                not null,
    NETSUITE_ACCOUNTID     bigint,
    NETSUITE_CUSTOMERID    bigint                     not null,
    AMOUNT                 money,
    LEGACYSETTLEMENT_BATCH datetime                   not null,
    PROCESSED_ON           datetime,
    PROCESSING_ERROR       varchar(max),
    PROCESSING_STATUS      varchar(16)                not null,
    RESPONSE               varchar(max),
    CREATED_BY_APP         varchar(100)               not null,
    created_by             int      default 1         not null,
    created_on             datetime default getdate() not null,
    modified_by            int      default 1         not null,
    modified_by_app        varchar(100),
    modified_on            datetime default getdate()
)
go

create table tbl_STATES
(
    ID    int         not null
        constraint PK_tbl_STATES
            primary key
                with (fillfactor = 90),
    NAME  varchar(50) not null,
    STATE varchar(50) not null
)
go

create table tbl_STATUS
(
    ID     int identity
        constraint PK_tbl_STATUS
            primary key
                with (fillfactor = 90),
    STATUS varchar(50) not null
)
go

create table tbl_Sales
(
    ID            int identity
        constraint PK_tbl_Sales
            primary key,
    EID           int                                          not null,
    CARDTYPE      int                                          not null,
    RESULT        int
        constraint DF_tbl_Sales_RESULT default (-1)            not null,
    CREATIONDATE  datetime
        constraint DF_tbl_Sales_CREATIONDATE default getdate() not null,
    MRESULT       varchar(100),
    FNAME         varchar(100)                                 not null,
    LNAME         varchar(100)                                 not null,
    ADDRESS       varchar(100)                                 not null,
    ZIP           varchar(100)                                 not null,
    CARDNUM       varchar(200)                                 not null,
    CVV           varchar(200)                                 not null,
    CARDMONTH     varchar(200)                                 not null,
    CARDYEAR      varchar(200)                                 not null,
    AMT           money                                        not null,
    CATEGORY      varchar(150)
        constraint DF_tbl_Sales_CATEGORY default '',
    DESCRIPTION   varchar(150)
        constraint DF_tbl_Sales_DESCRIPTION default ''         not null,
    VOID          int
        constraint DF_tbl_Sales_VOID default 0                 not null,
    RAWRESPONSE   varchar(2000),
    TRANSACTIONID varchar(100)
)
go

exec sp_addextendedproperty 'MS_Description', '-1=Running, 0=Fail, 1=Success, 2=Return, 3=Check Payment', 'SCHEMA',
     'dbo', 'TABLE', 'tbl_Sales', 'COLUMN', 'RESULT'
go

create index IX_tbl_Sales_category_incl1
    on tbl_Sales (CATEGORY) include (EID, RESULT, CREATIONDATE, MRESULT)
    with (fillfactor = 90)
go

create table tbl_ScanIps
(
    ID         int identity
        constraint PK_tbl_ScanIps
            primary key,
    IPAddress  varchar(100) not null,
    Network    varchar(100) not null,
    DomainName varchar(100) not null,
    Location   varchar(100) not null
)
go

create table tbl_ScreeningRates
(
    ID           int identity
        constraint PK_tbl_ScreeningRates
            primary key,
    CLIENTID     int                                                    not null,
    SERVICE_TYPE int                                                    not null,
    CREATIONDATE datetime
        constraint DF_tbl_ScreeningRates_CREATIONDATE default getdate() not null,
    STATE        varchar(50)                                            not null,
    AMT          money                                                  not null
)
go

exec sp_addextendedproperty 'MS_Description', '1=MVR, 2=CBC', 'SCHEMA', 'dbo', 'TABLE', 'tbl_ScreeningRates', 'COLUMN',
     'SERVICE_TYPE'
go

create table tbl_SettlementDelta
(
    ID                int identity
        constraint PK_tbl_SettlementDelta
            primary key,
    CLIENTID          int                                                not null,
    INVOICEID         int,
    ICID              int                                                not null,
    ROLLUPID          int                                                not null,
    MASTERDEDUCTIONID int                                                not null,
    ICDEDUCTIONID     int                                                not null,
    IMPORTDETAILID    int                                                not null,
    CHECKDATE         datetime,
    CREATIONDATE      datetime
        constraint DF_tbl_SettlementDelta_CREATIONDATE default getdate() not null,
    ORIGINAL_AMT      money                                              not null,
    ACTUAL_AMT        money                                              not null,
    DESCR             varchar(100)                                       not null
)
go

create table tbl_SubPaySettlementControl
(
    Id           int identity
        constraint PK_tbl_SubPaySettlementControl
            primary key
                with (fillfactor = 90),
    ClientId     int                                                             not null,
    IsPaused     bit
        constraint DF_tbl_SubPaySettlementControl_IsPaused default 0             not null,
    CreationDate datetime
        constraint DF_tbl_SubPaySettlementControl_CreationDate default getdate() not null,
    ModifiedDate datetime
        constraint DF_tbl_SubPaySettlementControl_ModifiedDate default getdate() not null
)
go

create unique index UX_tbl_SubPaySettlementControl_ClientId
    on tbl_SubPaySettlementControl (ClientId)
    with (fillfactor = 90)
go

CREATE TRIGGER [dbo].[trg_Update_SubPaySettlementControl_ModifiedDate]
ON [dbo].[tbl_SubPaySettlementControl]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
    SET MODIFIEDDATE = GETDATE()
    FROM dbo.tbl_SubPaySettlementControl t
    INNER JOIN inserted i ON t.Id = i.Id
    INNER JOIN deleted d ON d.Id = i.Id
    WHERE ISNULL(i.IsPaused, 0) <> ISNULL(d.IsPaused, 0);
END;
go

create table tbl_SystemParameters
(
    ID         int identity
        constraint PK_tbl_SystemParameters_ID
            primary key,
    ParamGroup varchar(255) not null,
    ParamName  varchar(255) not null,
    ParamValue varchar(255)
)
go

create unique index IX_SP_GroupName
    on tbl_SystemParameters (ParamGroup, ParamName)
go

create table tbl_SystemParameters_Bak
(
    ID         int identity
        constraint PK_tbl_SystemParameters_Bak_ID
            primary key,
    ParamGroup varchar(255) not null,
    ParamName  varchar(255) not null,
    ParamValue varchar(255)
)
go

create table tbl_TCChangeOfAddressQue
(
    ID           int identity
        constraint PK_tbl_TCChangeOfAddressQue
            primary key,
    SENT         int
        constraint DF_tbl_TCChangeOfAddressQue_SENT default 0                 not null,
    CREATIONDATE datetime
        constraint DF_tbl_TCChangeOfAddressQue_CREATIONDATE default getdate() not null,
    DOB          datetime                                                     not null,
    REQUESTDATE  datetime,
    RESPONSEDATE datetime,
    TCAccount    varchar(100)                                                 not null,
    FNAME        varchar(100)                                                 not null,
    MNAME        varchar(100),
    LNAME        varchar(100)                                                 not null,
    ADDR1        varchar(100)                                                 not null,
    ADDR2        varchar(100),
    CITY         varchar(100)                                                 not null,
    STATE        varchar(100)                                                 not null,
    ZIP          varchar(100)                                                 not null,
    phMAIN       varchar(100),
    SSN          varchar(200)                                                 not null,
    EMAIL        varchar(200),
    RESPONSE     varchar(2000),
    REQUEST      varchar(2000)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_TCChangeOfAddressQue',
     'COLUMN', 'SENT'
go

create table tbl_TERMLOG
(
    ID            int identity
        constraint PK_tbl_TERMLOG
            primary key,
    ICID          int                                            not null,
    CREATIONDATE  datetime
        constraint DF_tbl_TERMLOG_CREATIONDATE default getdate() not null,
    TERMDELAY     datetime                                       not null,
    TERMCOMPLETED datetime
)
go

create table tbl_TRANSACTIONS
(
    ID                int identity (16400000, 1)
        constraint PK_tbl_TRANSACTIONS
            primary key,
    VOID              int
        constraint DF_tbl_TRANSACTIONS_VOID default 0                not null,
    TYPE              int                                            not null,
    USED              int
        constraint DF_tbl_TRANSACTIONS_USED default 0                not null,
    UID               int                                            not null,
    CLIENTID          int                                            not null,
    BANKID            int                                            not null,
    ICID              int                                            not null,
    ROLLUPID          int                                            not null,
    MASTERDEDUCTIONID int                                            not null,
    ICDEDUCTIONID     int
        constraint DF_tbl_TRANSACTIONS_ICDEDUCTIONID default 0       not null,
    INVOICEID         int
        constraint DF_tbl_TRANSACTIONS_INVOICEID default 0           not null,
    CLIENTASVENDOR    int
        constraint DF_tbl_TRANSACTIONS_CLIENTASVENDOR default 0      not null,
    CHECKDATE         datetime                                       not null,
    PAYPERIOD         int,
    IMPORTDETAILID    int,
    CREATIONDATE      datetime
        constraint DF_tbl_transactions_timestamp_1 default getdate() not null,
    AMT               money                                          not null,
    DESCR             varchar(100)                                   not null,
    settlement_id     uniqueidentifier,
    icm_settlement_id uniqueidentifier
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=YesPaid', 'SCHEMA', 'dbo', 'TABLE', 'tbl_TRANSACTIONS',
     'COLUMN', 'CLIENTASVENDOR'
go

create index IX_tbl_TRANSACTIONS_icmstlid_chkdt_incl_invid_crdate
    on tbl_TRANSACTIONS (icm_settlement_id, CHECKDATE) include (INVOICEID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_cliid_incl_3
    on tbl_TRANSACTIONS (CLIENTID) include (ID, ICID, MASTERDEDUCTIONID, PAYPERIOD, AMT, DESCR)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_used_cliid_mastdedid_incl1
    on tbl_TRANSACTIONS (USED, CLIENTID, MASTERDEDUCTIONID) include (ICID, AMT, settlement_id, icm_settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_cliid_mastdedid_incl1
    on tbl_TRANSACTIONS (CLIENTID, MASTERDEDUCTIONID) include (AMT, DESCR, UID, ID, USED)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_void_icid_incl_id_cliid
    on tbl_TRANSACTIONS (VOID, ICID) include (ID, CLIENTID)
    with (fillfactor = 90)
go

create index IX_5755_5754_tbl_TRANSACTIONS_icid_invid_mastdedid
    on tbl_TRANSACTIONS (ICID, INVOICEID, MASTERDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_mastdedid_incl_icid
    on tbl_TRANSACTIONS (MASTERDEDUCTIONID) include (ICID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_cliid_incl_id_invid
    on tbl_TRANSACTIONS (CLIENTID) include (ID, INVOICEID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_used_rlupid_incl1
    on tbl_TRANSACTIONS (USED, ROLLUPID) include (ID, ICID, MASTERDEDUCTIONID, INVOICEID, AMT, DESCR)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_used_cliid_incl1
    on tbl_TRANSACTIONS (USED, CLIENTID) include (ID, VOID, TYPE, UID, BANKID, ICID, ROLLUPID, MASTERDEDUCTIONID,
                                                  ICDEDUCTIONID, INVOICEID, CLIENTASVENDOR, CHECKDATE, PAYPERIOD,
                                                  IMPORTDETAILID, CREATIONDATE, AMT, DESCR, settlement_id,
                                                  icm_settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_cliid_incl1
    on tbl_TRANSACTIONS (CLIENTID) include (MASTERDEDUCTIONID, AMT, settlement_id, icm_settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_cliid_incl2
    on tbl_TRANSACTIONS (CLIENTID) include (ID, MASTERDEDUCTIONID, CLIENTASVENDOR)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_cliid_stmtid
    on tbl_TRANSACTIONS (CLIENTID, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_cliid_masdedid_incl2
    on tbl_TRANSACTIONS (CLIENTID, MASTERDEDUCTIONID) include (ICID, AMT, settlement_id, icm_settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_used_cliid_mstdedid_incl1
    on tbl_TRANSACTIONS (USED, CLIENTID, MASTERDEDUCTIONID) include (ID, ICID, INVOICEID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_chkdt_incl_id_icid
    on tbl_TRANSACTIONS (CHECKDATE) include (ID, ICID)
    with (fillfactor = 90)
go

create table tbl_TRANSACTIONS_CLIENT_TEMP
(
    ID                int identity
        constraint PK_tbl_TRANSACTIONS_CLIENT_TEMP
            primary key,
    TYPE              int                                                         not null,
    USED              int
        constraint DF_tbl_TRANSACTIONS_CLIENT_TEMP_USED default 0                 not null,
    UID               int                                                         not null,
    CLIENTID          int                                                         not null,
    ICID              int                                                         not null,
    ROLLUPID          int                                                         not null,
    GUID_NEWTECH      varchar(200),
    MASTERDEDUCTIONID int                                                         not null,
    PAYPERIOD         int,
    IMPORTDETAILID    int,
    CREATIONDATE      datetime
        constraint DF_tbl_TRANSACTIONS_CLIENT_TEMP_CREATIONDATE default getdate() not null,
    AMT               money                                                       not null,
    DESCR             varchar(100)                                                not null,
    settlement_id     uniqueidentifier,
    icm_settlement_id uniqueidentifier
)
go

create index IX_tbl_trans_client_tmp_icid_impdetailid_incl_amt
    on tbl_TRANSACTIONS_CLIENT_TEMP (ICID, IMPORTDETAILID) include (AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_CLIENT_TEMP_cliid_incl_gdnwtch
    on tbl_TRANSACTIONS_CLIENT_TEMP (CLIENTID) include (GUID_NEWTECH)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_CLIENT_TEMP_used_incl_cliid_crdate
    on tbl_TRANSACTIONS_CLIENT_TEMP (USED) include (CLIENTID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_CLIENT_TEMP_cliid_payperd
    on tbl_TRANSACTIONS_CLIENT_TEMP (CLIENTID, PAYPERIOD)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_CLIENT_TEMP_cliid_stlmtid
    on tbl_TRANSACTIONS_CLIENT_TEMP (CLIENTID, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_CLIENT_TEMP_used_cliid_incl_id
    on tbl_TRANSACTIONS_CLIENT_TEMP (USED, CLIENTID) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmp_cliid_incl_id_used
    on tbl_TRANSACTIONS_CLIENT_TEMP (CLIENTID) include (ID, USED)
    with (fillfactor = 90)
go

create index IX_tbl_trans_cli_temp_cliid_incl1
    on tbl_TRANSACTIONS_CLIENT_TEMP (CLIENTID) include (TYPE, UID, ICID, ROLLUPID, GUID_NEWTECH, MASTERDEDUCTIONID,
                                                        PAYPERIOD, IMPORTDETAILID, AMT, DESCR, settlement_id,
                                                        icm_settlement_id)
    with (fillfactor = 90)
go

create table tbl_TRANSACTIONS_CLIENT_TEMP_Original
(
    ID                int identity
        constraint PK_tbl_TRANSACTIONS_CLIENT_TEMP_Original
            primary key,
    TYPE              int                                                                  not null,
    USED              int
        constraint DF_tbl_TRANSACTIONS_CLIENT_TEMP_Original_USED default 0                 not null,
    UID               int                                                                  not null,
    CLIENTID          int                                                                  not null,
    ICID              int                                                                  not null,
    ROLLUPID          int                                                                  not null,
    GUID_NEWTECH      varchar(200),
    MASTERDEDUCTIONID int                                                                  not null,
    PAYPERIOD         int,
    IMPORTDETAILID    int,
    CREATIONDATE      datetime
        constraint DF_tbl_TRANSACTIONS_CLIENT_TEMP_Original_CREATIONDATE default getdate() not null,
    AMT               money                                                                not null,
    DESCR             varchar(100)                                                         not null,
    settlement_id     uniqueidentifier,
    icm_settlement_id uniqueidentifier
)
go

create index IX_tbl_tns_cli_tmp_orig_cliid_incl_guidnwtch
    on tbl_TRANSACTIONS_CLIENT_TEMP_Original (CLIENTID) include (GUID_NEWTECH)
    with (fillfactor = 90)
go

create table tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P
(
    ID                  int identity
        constraint PK_tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P
            primary key
                with (fillfactor = 90),
    TYPE                int                                                               not null,
    USED                int
        constraint DF_tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P_USED default 0                 not null,
    UID                 int                                                               not null,
    CLIENTID            int                                                               not null,
    ICID                int                                                               not null,
    ROLLUPID            int                                                               not null,
    GUID_NEWTECH        varchar(200),
    MASTERDEDUCTIONID   int                                                               not null,
    PAYPERIOD           int,
    IMPORTDETAILID      int,
    CREATIONDATE        datetime
        constraint DF_tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P_CREATIONDATE default getdate() not null,
    sent_to_stm_date    datetime,
    AMT                 money                                                             not null,
    DESCR               varchar(100)                                                      not null,
    settlement_id       uniqueidentifier,
    icm_settlement_id   uniqueidentifier,
    settlement_batch_id uniqueidentifier
)
go

create index IX_tbl_TrnsCliTmpStm4rp_stllmt_btch_id_incl1
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (settlement_batch_id) include (ICID, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStm4rp_stllmt_btch_id_incl_stmid
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (ICID, settlement_batch_id) include (settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStm4rp_stllmt_cliid_incl_sntstmdt
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (CLIENTID, sent_to_stm_date)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStm4rp_stllmt_btch_id_incl_cliid
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (settlement_batch_id) include (CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStm4rp_cliid_incl_stmid
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (CLIENTID) include (settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStm4rp_cliid_incl1
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (CLIENTID) include (ID, sent_to_stm_date, settlement_id, settlement_batch_id)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStm4rp_cliid_crdate_incl_1
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (CLIENTID, CREATIONDATE) include (ICID, IMPORTDETAILID, AMT, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStmR4p_cliid_stmid
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (CLIENTID, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_trans_cli_tmp_stm_cliid_imptdetid_sntostmdt_incl1
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (CLIENTID, IMPORTDETAILID, sent_to_stm_date) include (AMT, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANS_CLIENT_TEMP_STM_cliid_snttstmdt_incl_1
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (CLIENTID, sent_to_stm_date) include (IMPORTDETAILID, AMT, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_CLIENT_TEMP_STM_rllpid_stmbtchid_incl_stmid
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (ROLLUPID, settlement_batch_id) include (settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TrnsCliTmpStm4rp_stmid
    on tbl_TRANSACTIONS_CLIENT_TEMP_STM_R4P (settlement_id)
    with (fillfactor = 90)
go

create table tbl_TRANSACTIONS_HISTORY
(
    ID                int                                               not null
        constraint PK_tbl_TRANSACTIONS_HISTORY
            primary key
                with (fillfactor = 80),
    EQXTAX            int
        constraint DF_tbl_TRANSACTIONS_HISTORY_EQXTAX default 0         not null,
    INSCARDBATCH      int
        constraint DF_tbl_TRANSACTIONS_HISTORY_INSCARDBATCH_1 default 0 not null,
    DODEDUCTION       int
        constraint DF_tbl_TRANSACTIONS_HISTORY_DODEDUCTION default 0    not null,
    VOID              int
        constraint DF_tbl_TRANSACTIONS_HISTORY_VOID default 0           not null,
    TYPE              int                                               not null,
    USED              int                                               not null,
    UID               int                                               not null,
    CLIENTID          int                                               not null,
    BANKID            int                                               not null,
    ICID              int                                               not null,
    ROLLUPID          int                                               not null,
    MASTERDEDUCTIONID int                                               not null,
    ICDEDUCTIONID     int                                               not null,
    INVOICEID         int                                               not null,
    CLIENTASVENDOR    int
        constraint DF_tbl_TRANSACTIONS_HISTORY_CLIENTASVENDOR default 0 not null,
    CHECKDATE         datetime                                          not null,
    PAYPERIOD         int,
    IMPORTDETAILID    int,
    CREATIONDATE      datetime                                          not null,
    AMT               money                                             not null,
    DESCR             varchar(100)                                      not null,
    DD                int
        constraint DF_tbl_TRANSACTIONS_HISTORY_DD default (-1)          not null,
    settlement_id     uniqueidentifier,
    icm_settlement_id uniqueidentifier
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_TRANSACTIONS_HISTORY',
     'COLUMN', 'EQXTAX'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_TRANSACTIONS_HISTORY',
     'COLUMN', 'INSCARDBATCH'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes, 2=YesPaid', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_TRANSACTIONS_HISTORY', 'COLUMN', 'CLIENTASVENDOR'
go

exec sp_addextendedproperty 'MS_Description', '-1=Unpaid, 0=Check, 1=DD, 2=TC, 3=BE', 'SCHEMA', 'dbo', 'TABLE',
     'tbl_TRANSACTIONS_HISTORY', 'COLUMN', 'DD'
go

create index index_tbl_transactions_history_icid
    on tbl_TRANSACTIONS_HISTORY (ICID)
    with (fillfactor = 80)
go

create index IX_tbl_TRANSACTIONS_HISTORY_CLIENTID
    on tbl_TRANSACTIONS_HISTORY (CLIENTID)
    with (fillfactor = 80)
go

create index IX_tbl_TRANSACTIONS_HISTORY_MASTERDEDUCTIONID
    on tbl_TRANSACTIONS_HISTORY (MASTERDEDUCTIONID)
    with (fillfactor = 80)
go

create index IX_bl_TRANSACTIONS_HISTORY_void_chkdt_incl1
    on tbl_TRANSACTIONS_HISTORY (VOID, CHECKDATE) include (ICID, MASTERDEDUCTIONID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_CHECKDATE
    on tbl_TRANSACTIONS_HISTORY (CHECKDATE) include (CLIENTID, ICID, DESCR)
    with (fillfactor = 80)
go

create index IX_tbl_trans_hist_doded_void_mastdedid_clientid_incl_amt
    on tbl_TRANSACTIONS_HISTORY (DODEDUCTION, VOID, MASTERDEDUCTIONID, CLIENTID) include (AMT)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_mastdedid_checkdate_incl_icid
    on tbl_TRANSACTIONS_HISTORY (MASTERDEDUCTIONID, CHECKDATE) include (ICID)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_mastdedid_invid_incl_amt
    on tbl_TRANSACTIONS_HISTORY (MASTERDEDUCTIONID, INVOICEID) include (AMT)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_invid_incl_mastdedid_amt
    on tbl_TRANSACTIONS_HISTORY (INVOICEID) include (MASTERDEDUCTIONID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_icmsetid_chkdate_incl1
    on tbl_TRANSACTIONS_HISTORY (icm_settlement_id, CHECKDATE) include (INVOICEID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_rollid_crdate
    on tbl_TRANSACTIONS_HISTORY (ROLLUPID, CREATIONDATE)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_chkdate_incl_1
    on tbl_TRANSACTIONS_HISTORY (CHECKDATE) include (INVOICEID, CREATIONDATE, icm_settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_void_mastdedid_icdedid_chkdt_incl1
    on tbl_TRANSACTIONS_HISTORY (VOID, MASTERDEDUCTIONID, ICDEDUCTIONID, CHECKDATE) include (CLIENTID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_mastdedid_iddedid_crdt_incl1
    on tbl_TRANSACTIONS_HISTORY (MASTERDEDUCTIONID, ICDEDUCTIONID, CREATIONDATE) include (ID, VOID, CHECKDATE, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_mastdedid_crdt_incl1
    on tbl_TRANSACTIONS_HISTORY (MASTERDEDUCTIONID, CREATIONDATE) include (DODEDUCTION, VOID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_vd_cliid_chkdt_incl_icid
    on tbl_TRANSACTIONS_HISTORY (VOID, CLIENTID, CHECKDATE) include (ICID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_icid_invid_mastdedid_incl1
    on tbl_TRANSACTIONS_HISTORY (ICID, INVOICEID, MASTERDEDUCTIONID) include (CLIENTID, AMT, DESCR)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_stlmtid_incl_cliid
    on tbl_TRANSACTIONS_HISTORY (settlement_id) include (CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_doded_void_mastdedid_ptcover_1
    on tbl_TRANSACTIONS_HISTORY (DODEDUCTION, VOID, MASTERDEDUCTIONID, ICDEDUCTIONID, CHECKDATE) include (ID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_doded_void_icid_mastdedid_ptcover_1
    on tbl_TRANSACTIONS_HISTORY (DODEDUCTION, VOID, ICID, MASTERDEDUCTIONID) include (ID, CHECKDATE, AMT, ICDEDUCTIONID, CLIENTID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_void_icid_cliid_incl1
    on tbl_TRANSACTIONS_HISTORY (VOID, ICID, CLIENTID) include (MASTERDEDUCTIONID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_void_icid_mastdedid_chkdt_incl1
    on tbl_TRANSACTIONS_HISTORY (VOID, ICID, MASTERDEDUCTIONID, CHECKDATE) include (CLIENTID, AMT, DESCR)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_vd_mdid_iddid_chkdt_incl_cliid_icid
    on tbl_TRANSACTIONS_HISTORY (VOID, MASTERDEDUCTIONID, ICDEDUCTIONID, CHECKDATE) include (CLIENTID, ICID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_dodedid_void_icdedid_incl_amt
    on tbl_TRANSACTIONS_HISTORY (DODEDUCTION, VOID, ICDEDUCTIONID) include (AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_void_cliasvend_incl1
    on tbl_TRANSACTIONS_HISTORY (VOID, CLIENTASVENDOR) include (CLIENTID, INVOICEID, CHECKDATE, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_doded_void_icid_mastdedid_incl_1
    on tbl_TRANSACTIONS_HISTORY (DODEDUCTION, VOID, ICID, MASTERDEDUCTIONID) include (ID, BANKID, INVOICEID, CHECKDATE, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_invid_mastdedid_crdt_incl_1
    on tbl_TRANSACTIONS_HISTORY (INVOICEID, MASTERDEDUCTIONID, CREATIONDATE) include (ID, CLIENTID, ROLLUPID, ICDEDUCTIONID, AMT, DESCR)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_invid_crdt_incl1
    on tbl_TRANSACTIONS_HISTORY (INVOICEID, CREATIONDATE) include (CLIENTID, ICID, ROLLUPID, CHECKDATE, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANS_HIST_void_imptdetid_crdt_amt_incl_1
    on tbl_TRANSACTIONS_HISTORY (VOID, IMPORTDETAILID, CREATIONDATE, AMT) include (ICID, INVOICEID, CHECKDATE, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANS_HIST_void_stlmntid_crdt_amt_incl_1
    on tbl_TRANSACTIONS_HISTORY (VOID, settlement_id, IMPORTDETAILID, CREATIONDATE, AMT) include (ICID, INVOICEID, CHECKDATE)
    with (fillfactor = 90)
go

create index IX_tbl_trans_hist_icid_incl_1
    on tbl_TRANSACTIONS_HISTORY (ICID) include (VOID, CLIENTID, ROLLUPID, MASTERDEDUCTIONID, INVOICEID, CHECKDATE, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_HISTORY_rllpid_invid_imptdtlid
    on tbl_TRANSACTIONS_HISTORY (ROLLUPID, INVOICEID, IMPORTDETAILID)
    with (fillfactor = 100)
go

create table tbl_TRANSACTIONS_HISTORY_ICID
(
    ICID int not null
)
go

create table tbl_TRANSACTIONS_HISTORY__DELETE_LOG
(
    ID                          bigint identity,
    tbl_TRANSACTIONS_HISTORY_ID int          not null,
    DELETED_ON                  datetime     not null,
    DELETED_REASON              varchar(max) not null,
    DELETED_REASON_ID           int          not null,
    EQXTAX                      int          not null,
    INSCARDBATCH                int          not null,
    DODEDUCTION                 int          not null,
    VOID                        int          not null,
    TYPE                        int          not null,
    USED                        int          not null,
    UID                         int          not null,
    CLIENTID                    int          not null,
    BANKID                      int          not null,
    ICID                        int          not null,
    ROLLUPID                    int          not null,
    MASTERDEDUCTIONID           int          not null,
    ICDEDUCTIONID               int          not null,
    INVOICEID                   int          not null,
    CLIENTASVENDOR              int          not null,
    CHECKDATE                   datetime     not null,
    PAYPERIOD                   int,
    IMPORTDETAILID              int,
    CREATIONDATE                datetime     not null,
    AMT                         money        not null,
    DESCR                       varchar(100) not null,
    DD                          int          not null
)
go

create table tbl_TRANSACTIONS_TEMP
(
    ID                int identity
        constraint PK_tbl_TRANSACTIONS_TEMP
            primary key
                with (fillfactor = 90),
    TYPE              int                                                  not null,
    USED              int
        constraint DF_tbl_TRANSACTIONS_TEMP_USED default 0                 not null,
    UID               int                                                  not null,
    CLIENTID          int                                                  not null,
    ICID              int                                                  not null,
    ROLLUPID          int                                                  not null,
    MASTERDEDUCTIONID int                                                  not null,
    ICDEDUCTIONID     int
        constraint DF_tbl_TRANSACTIONS_TEMP_ICDEDUCTIONID default 0        not null,
    PAYPERIOD         int,
    IMPORTDETAILID    int,
    CREATIONDATE      datetime
        constraint DF_tbl_TRANSACTIONS_TEMP_CREATIONDATE default getdate() not null,
    AMT               money                                                not null,
    DESCR             varchar(100)                                         not null,
    settlement_id     uniqueidentifier,
    icm_settlement_id uniqueidentifier
)
go

create index IX_tbl_trans_temp_clientid_incl_cover1
    on tbl_TRANSACTIONS_TEMP (CLIENTID) include (ID, TYPE, UID, ICID, ROLLUPID, MASTERDEDUCTIONID, ICDEDUCTIONID,
                                                 IMPORTDETAILID, AMT, DESCR, settlement_id, icm_settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_TEMP_icid_mastdedid
    on tbl_TRANSACTIONS_TEMP (ICID, MASTERDEDUCTIONID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_TEMP_icdedid_incl_id_amt
    on tbl_TRANSACTIONS_TEMP (ICDEDUCTIONID) include (ID, AMT)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_TEMP_cliid_mastdedid_incl_icid
    on tbl_TRANSACTIONS_TEMP (CLIENTID, MASTERDEDUCTIONID) include (ICID)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_TEMP_cliid_incl2
    on tbl_TRANSACTIONS_TEMP (CLIENTID) include (ID, TYPE, UID, ICID, ROLLUPID, MASTERDEDUCTIONID, ICDEDUCTIONID,
                                                 PAYPERIOD, IMPORTDETAILID, AMT, DESCR)
    with (fillfactor = 90)
go

create index IX_tbl_TRANSACTIONS_TEMP_cliid_mastdedid_incl_1
    on tbl_TRANSACTIONS_TEMP (CLIENTID, MASTERDEDUCTIONID) include (ICID, ROLLUPID, IMPORTDETAILID, AMT)
    with (fillfactor = 90)
go

create table tbl_ThreePDCommissions
(
    ID                int identity
        constraint PK_tbl_ThreePDCommissions
            primary key,
    PROCESSED         int
        constraint DF_tbl_ThreePDCommissions_PROCESSED default 0            not null,
    VOID              int
        constraint DF_tbl_ThreePDCommissions_VOID default 0                 not null,
    ICID              int                                                   not null,
    ISCOMMITTED       int
        constraint DF_tbl_ThreePDCommissions_COMMITTED default 0            not null,
    CHECKID           int
        constraint DF_tbl_ThreePDCommissions_CHECKID default 0              not null,
    BILLINGFLAG       int
        constraint DF_tbl_ThreePDCommissions_BILLINGFLAG default 0          not null,
    PROCESSEDDATE     datetime,
    CREATIONDATE      datetime
        constraint DF_tbl_ThreePDCommissions_CREATIONDATE default getdate() not null,
    CHECKDATE         datetime                                              not null,
    PERIODSTART       datetime                                              not null,
    PERIODEND         datetime                                              not null,
    CONTRACTNUMBER    varchar(50)                                           not null,
    ACTION            varchar(50)                                           not null,
    PAYRUNNUMBER      varchar(50)                                           not null,
    IMMEDIATEREQUEST  varchar(50)                                           not null,
    ACTIVITYLOCATION  varchar(50)                                           not null,
    ACTIVITYDATE      datetime                                              not null,
    DESCRIPTION       varchar(100)                                          not null,
    DETAILDESCRIPTION varchar(100),
    METHOD            varchar(50)                                           not null,
    AMOUNT            money                                                 not null,
    RATE              money                                                 not null,
    commission_id     uniqueidentifier,
    settlement_id     uniqueidentifier,
    MARKET            varchar(255),
    ROUTE_ID          varchar(255)
)
go

create index IX_tbl_ThreePDCommissionsCHECKID
    on tbl_ThreePDCommissions (CHECKID)
go

create index IX_tbl_ThreePDCommissions_void_stmid_chkid
    on tbl_ThreePDCommissions (VOID, settlement_id, CHECKID)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_void_chkid_stmid
    on tbl_ThreePDCommissions (VOID, CHECKID, settlement_id)
    with (fillfactor = 90)
go

create index IX_tbl_threepdcommissions_Cover1
    on tbl_ThreePDCommissions (PROCESSED, VOID, ISCOMMITTED, IMMEDIATEREQUEST, ICID) include (ACTIVITYLOCATION,
                                                                                              CONTRACTNUMBER,
                                                                                              PERIODSTART, PERIODEND,
                                                                                              PAYRUNNUMBER)
go

create index IX_tbl_threepdcommissions_iscomm_payrunnum
    on tbl_ThreePDCommissions (ISCOMMITTED, PAYRUNNUMBER)
    with (fillfactor = 90)
go

create index IX_tbl_threepdcommissions_void_payrunnum
    on tbl_ThreePDCommissions (VOID, PAYRUNNUMBER)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_processed_payrnnum_incl_id_void
    on tbl_ThreePDCommissions (PROCESSED, PAYRUNNUMBER) include (ID, VOID)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_processed_void_icid_iscomm_immedreq_incl1
    on tbl_ThreePDCommissions (PROCESSED, VOID, ICID, ISCOMMITTED, IMMEDIATEREQUEST) include (CONTRACTNUMBER, ACTIVITYLOCATION, DESCRIPTION, METHOD, AMOUNT, RATE)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_proc_icid_chkid_incl_id
    on tbl_ThreePDCommissions (PROCESSED, ICID, CHECKID) include (ID)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_proc_icid_immedreq_incl_1
    on tbl_ThreePDCommissions (PROCESSED, ICID, IMMEDIATEREQUEST) include (ID, CHECKDATE, PERIODEND)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_proc_iscomm_method_incl1
    on tbl_ThreePDCommissions (PROCESSED, ICID, ISCOMMITTED, METHOD) include (CONTRACTNUMBER, IMMEDIATEREQUEST,
                                                                              ACTIVITYLOCATION, DESCRIPTION, AMOUNT,
                                                                              RATE)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_proc_icid_iscomm_incl1
    on tbl_ThreePDCommissions (PROCESSED, ICID, ISCOMMITTED) include (CONTRACTNUMBER, IMMEDIATEREQUEST,
                                                                      ACTIVITYLOCATION, ACTIVITYDATE, DESCRIPTION,
                                                                      DETAILDESCRIPTION, METHOD, AMOUNT, RATE)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_chkid_incl1
    on tbl_ThreePDCommissions (CHECKID) include (CONTRACTNUMBER, IMMEDIATEREQUEST, ACTIVITYLOCATION, DESCRIPTION,
                                                 METHOD, AMOUNT, RATE)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_void_chkdt_incl_icid_perend
    on tbl_ThreePDCommissions (VOID, CHECKDATE) include (ICID, PERIODEND)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_commid
    on tbl_ThreePDCommissions (commission_id)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDCommissions_stmid_incl_id_void
    on tbl_ThreePDCommissions (settlement_id) include (ID, VOID)
    with (fillfactor = 90)
go

create table tbl_ThreePDDeductions
(
    ID                      int identity
        constraint PK_tbl_ThreePDDeductions
            primary key,
    ICID                    int                                            not null,
    DEDUCTIONID             int                                            not null,
    PROCESSED               int
        constraint DF_tbl_ThreePDDeductions_PROCESSED default 0            not null,
    DEDUCTIONTYPE           int                                            not null,
    WEEKS                   int                                            not null,
    ORIGINALEFFECTIVEDATE   datetime,
    PROCESSEDDATE           datetime,
    CREATIONDATE            datetime
        constraint DF_tbl_ThreePDDeductions_CREATIONDATE default getdate() not null,
    EFFECTIVEDATE           datetime                                       not null,
    CONTRACTNUMBER          varchar(50)                                    not null,
    ACTION                  varchar(50)                                    not null,
    DESCRIPTION             varchar(200)                                   not null,
    WEEKLYAMOUNT            money                                          not null,
    contractor_deduction_id uniqueidentifier,
    target_amount           money
        constraint DF_tbl_ThreePDDeductions_target_amount default 0        not null
)
go

create index IX_tbl_ThreePDDeductions_dedid_incl_desc
    on tbl_ThreePDDeductions (DEDUCTIONID) include (DESCRIPTION)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDDeductions_icid_process_weeks
    on tbl_ThreePDDeductions (ICID, PROCESSED, WEEKS)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDDeductions_icid_dedid_action
    on tbl_ThreePDDeductions (ICID, DEDUCTIONID, ACTION)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDDeductions_act_incl_dedid_desc
    on tbl_ThreePDDeductions (ACTION) include (DEDUCTIONID, DESCRIPTION)
    with (fillfactor = 90)
go

create index IX_tbl_ThreePDDeductions_contdedid_incl_dedid
    on tbl_ThreePDDeductions (contractor_deduction_id) include (DEDUCTIONID)
    with (fillfactor = 90)
go

create table tbl_ThreePDEscrow
(
    ID             int identity
        constraint PK_tbl_ThreePDEscrow
            primary key,
    ICID           int                                                 not null,
    ESCROWID       int                                                 not null,
    PROCESSED      int
        constraint DF_tbl_ThreePDEscrow_PROCESSED default 0            not null,
    PROCESSEDDATE  datetime,
    CREATIONDATE   datetime
        constraint DF_tbl_ThreePDEscrow_CREATIONDATE default getdate() not null,
    EFFECTIVEDATE  datetime                                            not null,
    CONTRACTNUMBER varchar(50)                                         not null,
    ACTION         varchar(50)                                         not null,
    WEEKLYAMOUNT   money                                               not null,
    TARGETBALANCE  money                                               not null
)
go

create table tbl_ThreePDXML
(
    ID            int identity
        constraint PK_tbl_ThreePDXML
            primary key,
    PROCESSED     int
        constraint DF_tbl_ThreePDXML_PROCESSED default 0            not null,
    VOID          int
        constraint DF_tbl_ThreePDXML_VOID default 0                 not null,
    METHOD        int                                               not null,
    PROCESSEDDATE datetime,
    CREATIONDATE  datetime
        constraint DF_tbl_ThreePDXML_CREATIONDATE default getdate() not null,
    PAYRUNNUMBER  varchar(50),
    XMLFILE       text                                              not null
)
go

create table tbl_USERS
(
    ID             int identity
        constraint PK_tbl_USERS
            primary key
                with (fillfactor = 90),
    LOGCOUNT       int
        constraint DF_tbl_USERS_LOGCOUNT default 0             not null,
    LOGINDATE      datetime
        constraint DF_tbl_USERS_LOGINDATE default getdate()    not null,
    CREATIONDATE   datetime
        constraint DF_tbl_USERS_CREATIONDATE default getdate() not null,
    UPDATED        int
        constraint DF_tbl_USERS_UPDATED default 0              not null,
    CLIENTID       int                                         not null,
    DISABLED       int                                         not null,
    PROCESSOR      int                                         not null,
    CLOSER         int                                         not null,
    CARDS          int                                         not null,
    ADMIN          int                                         not null,
    CHECKSEARCH    int                                         not null,
    AUDITOR        int                                         not null,
    RECONCILER     int                                         not null,
    REPORTS        int                                         not null,
    COMMISION      int                                         not null,
    MANAGER        int                                         not null,
    PAPERLESS      int                                         not null,
    ESIGNDOCS      int                                         not null,
    FNAME          varchar(100)                                not null,
    LNAME          varchar(100)                                not null,
    MNAME          varchar(100),
    EMAIL          varchar(128)                                not null,
    USERNAME       varchar(100)                                not null,
    PASSWORD       varchar(10)                                 not null,
    PHONE          varchar(50)                                 not null,
    PHONE_EXT      varchar(50),
    ADDRESS1       varchar(100),
    ADDRESS2       varchar(100),
    CITY           varchar(50),
    STATE          varchar(50),
    ZIP            varchar(50),
    FAX            varchar(50),
    LOGIN_PASSWORD varchar(256)
)
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_USERS', 'COLUMN',
     'PAPERLESS'
go

exec sp_addextendedproperty 'MS_Description', '0=No, 1=Yes', 'SCHEMA', 'dbo', 'TABLE', 'tbl_USERS', 'COLUMN',
     'ESIGNDOCS'
go

create index IX_tbl_USERS_disabl_processor_incl1
    on tbl_USERS (DISABLED, PROCESSOR) include (ID, FNAME, LNAME)
    with (fillfactor = 90)
go

create index IX_tbl_USERS_username
    on tbl_USERS (USERNAME)
    with (fillfactor = 90)
go

create table tbl_USERSCLIENTS
(
    ID           int identity
        constraint PK_tbl_UsersClients
            primary key,
    USERID       int                                                  not null
        constraint FK_tbl_USERSCLIENTS_tbl_USERS
            references tbl_USERS,
    CLIENTID     int                                                  not null,
    CREATIONDATE datetime
        constraint DF_tbl_UsersClients_CREATIONDATE default getdate() not null
)
go

create table tbl_UnpaidExpenses
(
    ID                int identity
        constraint PK_tbl_UnpaidExpenses
            primary key
                with (fillfactor = 80),
    CLIENTID          int                                               not null,
    INVOICEID         int                                               not null,
    ICID              int                                               not null,
    ROLLUPID          int                                               not null,
    MASTERDEDUCTIONID int                                               not null,
    ICDEDUCTIONID     int                                               not null,
    IMPORTDETAILID    int                                               not null,
    CHECKDATE         datetime                                          not null,
    CREATIONDATE      datetime
        constraint DF_tbl_UnpaidExpenses_CREATIONDATE default getdate() not null,
    AMT               money                                             not null,
    DESCR             varchar(100)                                      not null
)
go

create index IX_tbl_UnpaidExpenses_cliid_invid
    on tbl_UnpaidExpenses (CLIENTID, INVOICEID)
    with (fillfactor = 90)
go

create index IX_tbl_UnpaidExpenses_invid
    on tbl_UnpaidExpenses (INVOICEID)
    with (fillfactor = 90)
go

create table tbl_VINS
(
    ID           int identity
        constraint PK_tbl_VINS
            primary key,
    BYPASS       int                                          not null,
    CLIENTID     int                                          not null,
    VYEAR        int
        constraint DF_tbl_VINS_VYEAR default 2007             not null,
    CREATIONDATE datetime
        constraint DF_tbl_VINS_CREATIONDATE default getdate() not null,
    VIN          varchar(100)                                 not null,
    MAKE         varchar(100),
    MODEL        varchar(100),
    GVW          varchar(100),
    TYPE         varchar(100)
        constraint DF_tbl_VINS_TYPE default 'Passenger Car'   not null,
    VALID        varchar(100),
    INFO         varchar(4000)
)
go

create table tbl_XMLPOST
(
    ID           int identity
        constraint PK_tbl_XMLPOST
            primary key,
    UID          int                                             not null,
    CREATIONDATE datetime
        constraint DF_tbl_XMLPOST_CREATIONDATE default getdate() not null
)
go

create table tbl_ZipCodes
(
    CountryName varchar(100) not null,
    ZIPCode     varchar(100) not null,
    ZIPCodeType varchar(100) not null,
    City        varchar(100) not null,
    CityType    varchar(100) not null,
    County      varchar(100) not null,
    CountyFIPS  varchar(100) not null,
    State       varchar(100) not null,
    StateCode   varchar(100) not null,
    StateFIPS   varchar(100) not null,
    MSACode     varchar(100) not null,
    AreaCode    varchar(100) not null,
    TimeZone    varchar(100) not null,
    UTC         varchar(100) not null,
    DST         varchar(100) not null,
    Latitude    float        not null,
    Longitude   float        not null
)
go

create index IX_tbl_ZipCodes_stcode_cntryname
    on tbl_ZipCodes (StateCode) include (CountryName)
    with (fillfactor = 90)
go

create table tbl_checks_history_keepfor90days_20220418
(
    ID                      int      not null,
    IMPORT                  int      not null,
    QUE                     int      not null,
    DD                      int      not null,
    PP                      int      not null,
    PPVOID                  int      not null,
    RVOID                   int      not null,
    RNUM                    int      not null,
    RCLIENT                 int      not null,
    TYPE                    int      not null,
    PAYPERIOD               int      not null,
    INVOICEID               int      not null,
    CHECK_DATE              datetime not null,
    VOID_DATE               datetime,
    CHCK                    int      not null,
    AMT                     money    not null,
    CREATIONDATE            datetime not null,
    BANKID                  int      not null,
    CLIENTID                int      not null,
    acctid                  int      not null,
    ICID                    int      not null,
    ROLLUPID                int      not null,
    id3rdParty              int,
    memo                    varchar(50),
    VOID                    int      not null,
    SUSPEND                 int      not null,
    RECONCILE               int      not null,
    RECONCILEDATE           datetime,
    RECONCILESTATEMENTDATE  datetime,
    RECONCILEUSER           int      not null,
    ManifestId              int      not null,
    HeldFund                int      not null,
    HeldFundDate            datetime,
    ReleaseFund             int      not null,
    ReleaseFundDate         datetime,
    settlement_id           uniqueidentifier,
    icm_settlement_id       uniqueidentifier,
    notified                bit      not null,
    auto_master_sent        int      not null,
    queued_for_notification bit      not null
)
go

create table tbl_eServicesCommissions
(
    ID                int identity
        constraint PK_tbl_eServicesCommissions
            primary key,
    PROCESSED         int
        constraint DF_tbl_eServicesCommissions_PROCESSED default 0              not null,
    VOID              int
        constraint DF_tbl_eServicesCommissions_VOID default 0                   not null,
    ICID              int                                                       not null,
    ISCOMMITTED       int
        constraint DF_tbl_eServicesCommissions_COMMITTED default 0              not null,
    CHECKID           int
        constraint DF_tbl_eServicesCommissions_CHECKID default 0                not null,
    ROLLOVERCOUNT     int
        constraint DF_tbl_eServicesCommissions_ROLLCOUNT default 0              not null,
    tGUID             uniqueidentifier
        constraint DF_tbl_eServicesCommissions_tGUID default newid()            not null,
    PROCESSEDDATE     datetime,
    CREATIONDATE      datetime
        constraint DF_tbl_eServicesCommissions_CREATIONDATE default getdate()   not null,
    CHECKDATE         datetime                                                  not null,
    ORIGINALCHECKDATE datetime,
    PERIODSTART       datetime                                                  not null,
    PERIODEND         datetime                                                  not null,
    COMMISSIONTYPEID  varchar(50)                                               not null,
    CONTRACTNUMBER    varchar(50)                                               not null,
    ACTION            varchar(50)                                               not null,
    PAYRUNNUMBER      varchar(50)                                               not null,
    IMMEDIATEREQUEST  varchar(50)
        constraint DF_tbl_eServicesCommissions_IMMEDIATEREQUEST default 'false' not null,
    ACTIVITYLOCATION  varchar(50)                                               not null,
    ACTIVITYDATE      datetime                                                  not null,
    DESCRIPTION       varchar(100)                                              not null,
    DETAILDESCRIPTION varchar(100),
    METHOD            varchar(50)                                               not null,
    AMOUNT            money                                                     not null,
    RATE              money                                                     not null
)
go

create index IX_tbl_eServicesCommissions_ICID
    on tbl_eServicesCommissions (ICID)
go

create index IX_tbl_eServicesCommissions_CHECKDATE
    on tbl_eServicesCommissions (CHECKDATE)
go

create index IX_tbl_eServicesCommissions_CHECKDATE_ICID
    on tbl_eServicesCommissions (CHECKDATE, ICID)
go

create index IX_tbl_eServicesCommissions_CHECKID
    on tbl_eServicesCommissions (CHECKID)
go

create table tbl_eServicesDeductions
(
    ID               int identity
        constraint PK_tbl_eServicesDeductions
            primary key
                with (fillfactor = 80),
    ICID             int                                                       not null,
    PROCESSED        int
        constraint DF_tbl_eServicesDeductions_PROCESSED default 0              not null,
    DEDUCTIONTYPE    int                                                       not null,
    WEEKS            int                                                       not null,
    CHECKID          int
        constraint DF_tbl_eServicesDeductions_CHECKID default 0                not null,
    tGUID            uniqueidentifier
        constraint DF_tbl_eServicesDeductions_tGUID default newid()            not null,
    PROCESSEDDATE    datetime,
    CREATIONDATE     datetime
        constraint DF_tbl_eServicesDeductions_CREATIONDATE default getdate()   not null,
    EFFECTIVEDATE    datetime                                                  not null,
    DEDUCTIONID      varchar(50)                                               not null,
    CONTRACTNUMBER   varchar(50)                                               not null,
    PAYRUNNUMBER     varchar(50)                                               not null,
    IMMEDIATEREQUEST varchar(50)
        constraint DF_tbl_eServicesDeductions_IMMEDIATEREQUEST default 'false' not null,
    ACTION           varchar(50)                                               not null,
    DESCRIPTION      varchar(100)                                              not null,
    WEEKLYAMOUNT     money                                                     not null
)
go

create table tbl_eServicesXML
(
    ID            int identity
        constraint PK_tbl_eServicesXML
            primary key,
    PROCESSED     int
        constraint DF_tbl_eServicesXML_PROCESSED default 0            not null,
    VOID          int
        constraint DF_tbl_eServicesXML_VOID default 0                 not null,
    METHOD        int                                                 not null,
    CLIENTID      int                                                 not null,
    tGUID         uniqueidentifier
        constraint DF_tbl_eServicesXML_XMLGUID default newid()        not null,
    PROCESSEDDATE datetime,
    CREATIONDATE  datetime
        constraint DF_tbl_eServicesXML_CREATIONDATE default getdate() not null,
    PAYRUNNUMBER  varchar(50),
    XMLFILE       text                                                not null,
    UID           int,
    PARAMS        varchar(8000),
    RESPONSE      varchar(100),
    ERRORID       int
        constraint Default_tbl_eServicesXML_ERRORID default 0,
    ERRORMESSAGE  varchar(8000)
)
go

create table tbl_ic_deductions_zayzoon_data
(
    ID                 int         not null,
    SYSTEM             int         not null,
    UID                int         not null,
    MODIFYDATE         datetime    not null,
    CREATIONDATE       datetime    not null,
    CLIENTID           int         not null,
    ICID               int         not null,
    ICID_ROLLIN        int         not null,
    CLIENTDEDUCTIONID  int         not null,
    SUSPEND            int         not null,
    AUDIT              int         not null,
    AMOUNT             money       not null,
    VENDERID           varchar(50) not null,
    STATUS             int         not null,
    DURATION_TYPE      int         not null,
    NUMPAYMENTS        int         not null,
    ORIGINAL_AMT       money       not null,
    BALANCE            money       not null,
    REFERENCE1         varchar(50),
    IMMEDIATEREQUEST   varchar(50) not null,
    ESERVID            int,
    PROGRAMREFERENCE   varchar(50),
    ABEDocID           int         not null,
    ChildSupport       int         not null,
    CaseNumber         varchar(50),
    CaseNumberOverride varchar(50),
    FIPS               varchar(50),
    minvalue           money       not null,
    maxvalue           money       not null,
    ReferenceId        varchar(50) not null
)
go

create table temp_deductions_20210416
(
    categoryid      int          not null,
    NumericId       int          not null,
    contractor_guid uniqueidentifier,
    name            varchar(50)  not null,
    FNAME           varchar(50),
    lname           varchar(50)  not null,
    CATEGORY        varchar(50)  not null,
    DEDUCTION       varchar(100) not null,
    id              int          not null,
    STATUS          int          not null,
    AMOUNT          money        not null,
    done            bit          not null
)
go

create table whatever
(
    DEDUCTIONID             varchar(50) not null,
    contractor_deduction_id uniqueidentifier
)
go

create table zayzoon_pilot_clients
(
    id          int identity
        constraint PK_zayzoon_pilot_clients
            primary key,
    created_by  int         not null,
    created_on  datetime    not null,
    modified_by int         not null,
    modified_on datetime    not null,
    client_id   int         not null,
    status      varchar(20) not null,
    type        varchar(20)
)
go

