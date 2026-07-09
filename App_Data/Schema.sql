-- ============================================================
-- RETAIL IT PORTAL - FULL DATABASE SCHEMA
-- SQL Server 2012+  |  .NET Framework 4  |  ASP.NET Web Forms
-- ============================================================

USE master;
GO
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'RetailITPortal')
    CREATE DATABASE RetailITPortal;
GO
USE RetailITPortal;
GO

-- ============================================================
-- SECTION 1: MASTER / LOOKUP TABLES
-- ============================================================

IF OBJECT_ID('Departments','U') IS NULL
CREATE TABLE Departments (
    DepartmentID    INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName  NVARCHAR(100) NOT NULL,
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE()
);

IF OBJECT_ID('Stores','U') IS NULL
CREATE TABLE Stores (
    StoreID         INT IDENTITY(1,1) PRIMARY KEY,
    StoreCode       NVARCHAR(20) NOT NULL UNIQUE,
    StoreName       NVARCHAR(150) NOT NULL,
    StoreRegion     NVARCHAR(100),
    StoreZone       NVARCHAR(100),
    StoreCity       NVARCHAR(100),
    StoreState      NVARCHAR(100),
    StoreManager    NVARCHAR(150),
    ContactPhone    NVARCHAR(20),
    ContactEmail    NVARCHAR(150),
    OpeningDate     DATE,
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE(),
    ModifiedOn      DATETIME
);

-- ============================================================
-- SECTION 2: USERS & ROLES
-- ============================================================

IF OBJECT_ID('Roles','U') IS NULL
CREATE TABLE Roles (
    RoleID          INT IDENTITY(1,1) PRIMARY KEY,
    RoleName        NVARCHAR(100) NOT NULL UNIQUE,
    Description     NVARCHAR(500),
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE()
);

IF OBJECT_ID('Users','U') IS NULL
CREATE TABLE Users (
    UserID          INT IDENTITY(1,1) PRIMARY KEY,
    Username        NVARCHAR(100) NOT NULL UNIQUE,
    PasswordHash    NVARCHAR(256) NOT NULL,
    PasswordSalt    NVARCHAR(100) NOT NULL,
    FullName        NVARCHAR(150) NOT NULL,
    Email           NVARCHAR(150) NOT NULL UNIQUE,
    Phone           NVARCHAR(20),
    EmployeeCode    NVARCHAR(50),
    Designation     NVARCHAR(150),
    DepartmentID    INT REFERENCES Departments(DepartmentID),
    WorkLocation    NVARCHAR(50) DEFAULT 'Office', -- Office / Remote
    ReportingTo     INT,   -- self-ref UserID
    IsActive        BIT DEFAULT 1,
    IsContractor    BIT DEFAULT 0,
    LastLoginOn     DATETIME,
    CreatedOn       DATETIME DEFAULT GETDATE(),
    ModifiedOn      DATETIME
);

IF OBJECT_ID('UserRoles','U') IS NULL
CREATE TABLE UserRoles (
    UserRoleID      INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT NOT NULL REFERENCES Users(UserID),
    RoleID          INT NOT NULL REFERENCES Roles(RoleID),
    AssignedOn      DATETIME DEFAULT GETDATE(),
    AssignedBy      INT REFERENCES Users(UserID),
    UNIQUE(UserID, RoleID)
);

-- ============================================================
-- SECTION 3: WORKFLOW ENGINE
-- ============================================================

IF OBJECT_ID('WorkflowTypes','U') IS NULL
CREATE TABLE WorkflowTypes (
    WorkflowTypeID  INT IDENTITY(1,1) PRIMARY KEY,
    TypeCode        NVARCHAR(50) NOT NULL UNIQUE,  -- CR, TASK, MM, DISC, PARTNER
    TypeName        NVARCHAR(100) NOT NULL,
    Description     NVARCHAR(500),
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE()
);

IF OBJECT_ID('WorkflowStages','U') IS NULL
CREATE TABLE WorkflowStages (
    StageID         INT IDENTITY(1,1) PRIMARY KEY,
    WorkflowTypeID  INT NOT NULL REFERENCES WorkflowTypes(WorkflowTypeID),
    StageCode       NVARCHAR(100) NOT NULL,
    StageName       NVARCHAR(200) NOT NULL,
    StageOrder      INT NOT NULL,
    StageColor      NVARCHAR(20) DEFAULT '#6c757d', -- Bootstrap color hex
    IsInitial       BIT DEFAULT 0,
    IsFinal         BIT DEFAULT 0,
    RequiresNote    BIT DEFAULT 0,
    SLAHours        INT,   -- optional SLA in hours
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE(),
    UNIQUE(WorkflowTypeID, StageCode)
);

IF OBJECT_ID('WorkflowTransitions','U') IS NULL
CREATE TABLE WorkflowTransitions (
    TransitionID    INT IDENTITY(1,1) PRIMARY KEY,
    WorkflowTypeID  INT NOT NULL REFERENCES WorkflowTypes(WorkflowTypeID),
    FromStageID     INT NOT NULL REFERENCES WorkflowStages(StageID),
    ToStageID       INT NOT NULL REFERENCES WorkflowStages(StageID),
    TransitionLabel NVARCHAR(100),
    AllowedRoles    NVARCHAR(500),  -- comma separated RoleIDs
    IsActive        BIT DEFAULT 1
);

-- ============================================================
-- SECTION 4: PROJECTS
-- ============================================================

IF OBJECT_ID('Projects','U') IS NULL
CREATE TABLE Projects (
    ProjectID       INT IDENTITY(1,1) PRIMARY KEY,
    ProjectCode     NVARCHAR(50) NOT NULL UNIQUE,
    ProjectTitle    NVARCHAR(300) NOT NULL,
    ProjectType     NVARCHAR(50) DEFAULT 'Internal', -- Internal / Partner / Rollout
    Description     NVARCHAR(MAX),
    Priority        NVARCHAR(20) DEFAULT 'Medium',   -- Low/Medium/High/Critical
    DepartmentID    INT REFERENCES Departments(DepartmentID),
    WorkflowTypeID  INT REFERENCES WorkflowTypes(WorkflowTypeID),
    CurrentStageID  INT REFERENCES WorkflowStages(StageID),
    AssignedTo      INT REFERENCES Users(UserID),
    CreatedBy       INT REFERENCES Users(UserID),
    PlannedStartDate DATE,
    PlannedEndDate   DATE,
    ActualStartDate  DATE,
    ActualEndDate    DATE,
    EstimatedHours  DECIMAL(10,2),
    ActualHours     DECIMAL(10,2),
    BudgetAmount    DECIMAL(18,2),
    IsStoreRollout  BIT DEFAULT 0,  -- triggers store-wise tracking
    Tags            NVARCHAR(500),
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE(),
    ModifiedOn      DATETIME,
    ModifiedBy      INT REFERENCES Users(UserID)
);

IF OBJECT_ID('ProjectMembers','U') IS NULL
CREATE TABLE ProjectMembers (
    ProjectMemberID INT IDENTITY(1,1) PRIMARY KEY,
    ProjectID       INT NOT NULL REFERENCES Projects(ProjectID),
    UserID          INT NOT NULL REFERENCES Users(UserID),
    MemberRole      NVARCHAR(100),  -- Developer, Tester, PM, Viewer
    CanEdit         BIT DEFAULT 0,
    AddedOn         DATETIME DEFAULT GETDATE(),
    AddedBy         INT REFERENCES Users(UserID),
    UNIQUE(ProjectID, UserID)
);

IF OBJECT_ID('ProjectStatusHistory','U') IS NULL
CREATE TABLE ProjectStatusHistory (
    HistoryID       INT IDENTITY(1,1) PRIMARY KEY,
    ProjectID       INT NOT NULL REFERENCES Projects(ProjectID),
    FromStageID     INT REFERENCES WorkflowStages(StageID),
    ToStageID       INT NOT NULL REFERENCES WorkflowStages(StageID),
    ChangedBy       INT NOT NULL REFERENCES Users(UserID),
    ChangeReason    NVARCHAR(1000),
    ChangedOn       DATETIME DEFAULT GETDATE(),
    TimeSpentHours  DECIMAL(10,2)   -- hours spent in previous stage
);

-- ============================================================
-- SECTION 5: CHANGE REQUESTS (Development Workflow)
-- ============================================================

IF OBJECT_ID('ChangeRequests','U') IS NULL
CREATE TABLE ChangeRequests (
    CRID            INT IDENTITY(1,1) PRIMARY KEY,
    CRNumber        NVARCHAR(50) NOT NULL UNIQUE,   -- e.g. CR-2024-0001
    CRTitle         NVARCHAR(300) NOT NULL,
    Description     NVARCHAR(MAX),
    RequestedBy     INT REFERENCES Users(UserID),
    RequestedByDept INT REFERENCES Departments(DepartmentID),
    Priority        NVARCHAR(20) DEFAULT 'Medium',
    ApplicationName NVARCHAR(200),   -- which app/module
    ApplicationType NVARCHAR(100),   -- Oracle / .NET Web / .NET Windows / Android / Flutter
    ProjectID       INT REFERENCES Projects(ProjectID),
    WorkflowTypeID  INT REFERENCES WorkflowTypes(WorkflowTypeID),
    CurrentStageID  INT REFERENCES WorkflowStages(StageID),
    AssignedTo      INT REFERENCES Users(UserID),
    CreatedBy       INT REFERENCES Users(UserID),
    CreatedOn       DATETIME DEFAULT GETDATE(),
    PlannedDelivery DATE,
    ActualDelivery  DATE,
    EstimatedHours  DECIMAL(10,2),
    ActualHours     DECIMAL(10,2),
    IsActive        BIT DEFAULT 1,
    ModifiedOn      DATETIME,
    ModifiedBy      INT REFERENCES Users(UserID)
);

IF OBJECT_ID('CRStatusHistory','U') IS NULL
CREATE TABLE CRStatusHistory (
    HistoryID       INT IDENTITY(1,1) PRIMARY KEY,
    CRID            INT NOT NULL REFERENCES ChangeRequests(CRID),
    FromStageID     INT REFERENCES WorkflowStages(StageID),
    ToStageID       INT NOT NULL REFERENCES WorkflowStages(StageID),
    ChangedBy       INT NOT NULL REFERENCES Users(UserID),
    ChangeNote      NVARCHAR(2000),
    ChangedOn       DATETIME DEFAULT GETDATE(),
    TimeSpentHours  DECIMAL(10,2)
);

IF OBJECT_ID('CRBugs','U') IS NULL
CREATE TABLE CRBugs (
    BugID           INT IDENTITY(1,1) PRIMARY KEY,
    CRID            INT NOT NULL REFERENCES ChangeRequests(CRID),
    BugNumber       NVARCHAR(50) NOT NULL UNIQUE,
    BugTitle        NVARCHAR(300) NOT NULL,
    BugDescription  NVARCHAR(MAX),
    Severity        NVARCHAR(20) DEFAULT 'Medium',  -- Low/Medium/High/Critical
    BugType         NVARCHAR(50),  -- Bug / Enhancement / UI Issue
    ReportedBy      INT REFERENCES Users(UserID),
    AssignedTo      INT REFERENCES Users(UserID),
    Status          NVARCHAR(100) DEFAULT 'Open',
    FoundInTesting  NVARCHAR(100),  -- Testing Round
    ReportedOn      DATETIME DEFAULT GETDATE(),
    FixedOn         DATETIME,
    VerifiedOn      DATETIME,
    VerifiedBy      INT REFERENCES Users(UserID),
    Notes           NVARCHAR(2000)
);

-- ============================================================
-- SECTION 6: TASKS
-- ============================================================

IF OBJECT_ID('Tasks','U') IS NULL
CREATE TABLE Tasks (
    TaskID          INT IDENTITY(1,1) PRIMARY KEY,
    TaskNumber      NVARCHAR(50) NOT NULL UNIQUE,
    TaskTitle       NVARCHAR(300) NOT NULL,
    Description     NVARCHAR(MAX),
    TaskType        NVARCHAR(50) DEFAULT 'General',  -- General/Support/Research
    Priority        NVARCHAR(20) DEFAULT 'Medium',
    ProjectID       INT REFERENCES Projects(ProjectID),
    CRID            INT REFERENCES ChangeRequests(CRID),
    WorkflowTypeID  INT REFERENCES WorkflowTypes(WorkflowTypeID),
    CurrentStageID  INT REFERENCES WorkflowStages(StageID),
    AssignedTo      INT REFERENCES Users(UserID),
    AssignedBy      INT REFERENCES Users(UserID),
    CreatedBy       INT REFERENCES Users(UserID),
    CreatedOn       DATETIME DEFAULT GETDATE(),
    DueDate         DATE,
    CompletedOn     DATETIME,
    EstimatedHours  DECIMAL(10,2),
    ActualHours     DECIMAL(10,2),
    Tags            NVARCHAR(300),
    ParentTaskID    INT,  -- for sub-tasks
    IsActive        BIT DEFAULT 1,
    ModifiedOn      DATETIME,
    ModifiedBy      INT REFERENCES Users(UserID)
);

IF OBJECT_ID('TaskStatusHistory','U') IS NULL
CREATE TABLE TaskStatusHistory (
    HistoryID       INT IDENTITY(1,1) PRIMARY KEY,
    TaskID          INT NOT NULL REFERENCES Tasks(TaskID),
    FromStageID     INT REFERENCES WorkflowStages(StageID),
    ToStageID       INT NOT NULL REFERENCES WorkflowStages(StageID),
    ChangedBy       INT NOT NULL REFERENCES Users(UserID),
    ChangeNote      NVARCHAR(1000),
    ChangedOn       DATETIME DEFAULT GETDATE(),
    HoursLogged     DECIMAL(10,2)
);

-- ============================================================
-- SECTION 7: MEETING MINUTES
-- ============================================================

IF OBJECT_ID('Meetings','U') IS NULL
CREATE TABLE Meetings (
    MeetingID       INT IDENTITY(1,1) PRIMARY KEY,
    MeetingNumber   NVARCHAR(50) NOT NULL UNIQUE,
    MeetingTitle    NVARCHAR(300) NOT NULL,
    MeetingType     NVARCHAR(100),  -- Project Review / Sprint / Kickoff / Standup
    ProjectID       INT REFERENCES Projects(ProjectID),
    MeetingDate     DATETIME NOT NULL,
    Duration        INT,  -- minutes
    Location        NVARCHAR(200),  -- Room / Online
    MeetingLink     NVARCHAR(500),  -- Teams/Zoom link
    OrganizedBy     INT REFERENCES Users(UserID),
    CreatedBy       INT REFERENCES Users(UserID),
    Agenda          NVARCHAR(MAX),
    Summary         NVARCHAR(MAX),
    NextMeetingDate DATETIME,
    WorkflowTypeID  INT REFERENCES WorkflowTypes(WorkflowTypeID),
    CurrentStageID  INT REFERENCES WorkflowStages(StageID),
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE(),
    ModifiedOn      DATETIME
);

IF OBJECT_ID('MeetingAttendees','U') IS NULL
CREATE TABLE MeetingAttendees (
    AttendeeID      INT IDENTITY(1,1) PRIMARY KEY,
    MeetingID       INT NOT NULL REFERENCES Meetings(MeetingID),
    UserID          INT REFERENCES Users(UserID),
    ExternalName    NVARCHAR(150),   -- for non-system attendees
    ExternalEmail   NVARCHAR(150),
    Attended        BIT DEFAULT 0,
    AddedOn         DATETIME DEFAULT GETDATE()
);

IF OBJECT_ID('MeetingActionItems','U') IS NULL
CREATE TABLE MeetingActionItems (
    ActionID        INT IDENTITY(1,1) PRIMARY KEY,
    MeetingID       INT NOT NULL REFERENCES Meetings(MeetingID),
    ActionDescription NVARCHAR(2000) NOT NULL,
    AssignedTo      INT REFERENCES Users(UserID),
    DueDate         DATE,
    Priority        NVARCHAR(20) DEFAULT 'Medium',
    Status          NVARCHAR(50) DEFAULT 'Open',   -- Open/InProgress/Done/Deferred
    ConvertedToTaskID INT REFERENCES Tasks(TaskID),
    ConvertedToCRID   INT REFERENCES ChangeRequests(CRID),
    CompletedOn     DATETIME,
    Notes           NVARCHAR(1000),
    CreatedOn       DATETIME DEFAULT GETDATE()
);

-- ============================================================
-- SECTION 8: DISCUSSIONS
-- ============================================================

IF OBJECT_ID('Discussions','U') IS NULL
CREATE TABLE Discussions (
    DiscussionID    INT IDENTITY(1,1) PRIMARY KEY,
    DiscNumber      NVARCHAR(50) NOT NULL UNIQUE,
    DiscTitle       NVARCHAR(300) NOT NULL,
    Description     NVARCHAR(MAX),
    Category        NVARCHAR(100),  -- Technical / Process / Policy / Requirement
    ProjectID       INT REFERENCES Projects(ProjectID),
    CreatedBy       INT REFERENCES Users(UserID),
    WorkflowTypeID  INT REFERENCES WorkflowTypes(WorkflowTypeID),
    CurrentStageID  INT REFERENCES WorkflowStages(StageID),
    ResolutionNote  NVARCHAR(MAX),
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE(),
    ClosedOn        DATETIME,
    ModifiedOn      DATETIME
);

IF OBJECT_ID('DiscussionPoints','U') IS NULL
CREATE TABLE DiscussionPoints (
    PointID         INT IDENTITY(1,1) PRIMARY KEY,
    DiscussionID    INT NOT NULL REFERENCES Discussions(DiscussionID),
    PointText       NVARCHAR(MAX) NOT NULL,
    AddedBy         INT REFERENCES Users(UserID),
    AddedOn         DATETIME DEFAULT GETDATE(),
    ConvertedToTaskID INT REFERENCES Tasks(TaskID),
    IsResolved      BIT DEFAULT 0,
    ResolvedOn      DATETIME,
    ParentPointID   INT   -- for threaded replies
);

-- ============================================================
-- SECTION 9: STORE-WISE ROLLOUT TRACKING
-- ============================================================

IF OBJECT_ID('RolloutPlans','U') IS NULL
CREATE TABLE RolloutPlans (
    RolloutPlanID   INT IDENTITY(1,1) PRIMARY KEY,
    ProjectID       INT NOT NULL REFERENCES Projects(ProjectID),
    PlanName        NVARCHAR(200) NOT NULL,
    RolloutType     NVARCHAR(100),  -- Full / Phased / Region-wise
    PlannedStartDate DATE,
    PlannedEndDate   DATE,
    ActualStartDate  DATE,
    ActualEndDate    DATE,
    CreatedBy       INT REFERENCES Users(UserID),
    Notes           NVARCHAR(2000),
    IsActive        BIT DEFAULT 1,
    CreatedOn       DATETIME DEFAULT GETDATE()
);

IF OBJECT_ID('RolloutStages','U') IS NULL
CREATE TABLE RolloutStages (
    RolloutStageID  INT IDENTITY(1,1) PRIMARY KEY,
    StageCode       NVARCHAR(100) NOT NULL UNIQUE,
    StageName       NVARCHAR(200) NOT NULL,
    StageOrder      INT NOT NULL,
    StageColor      NVARCHAR(20) DEFAULT '#6c757d',
    IsFinal         BIT DEFAULT 0
);

IF OBJECT_ID('StoreRolloutTracking','U') IS NULL
CREATE TABLE StoreRolloutTracking (
    TrackingID      INT IDENTITY(1,1) PRIMARY KEY,
    RolloutPlanID   INT NOT NULL REFERENCES RolloutPlans(RolloutPlanID),
    StoreID         INT NOT NULL REFERENCES Stores(StoreID),
    CurrentStageID  INT REFERENCES RolloutStages(RolloutStageID),
    PlannedDate     DATE,
    ActualDate      DATE,
    AssignedTo      INT REFERENCES Users(UserID),
    TrainingDone    BIT DEFAULT 0,
    TrainingDate    DATE,
    TrainedBy       INT REFERENCES Users(UserID),
    UserManualSent  BIT DEFAULT 0,
    TechDocSent     BIT DEFAULT 0,
    PilotStartDate  DATE,
    PilotEndDate    DATE,
    GoLiveDate      DATE,
    Notes           NVARCHAR(2000),
    ModifiedOn      DATETIME,
    ModifiedBy      INT REFERENCES Users(UserID),
    UNIQUE(RolloutPlanID, StoreID)
);

IF OBJECT_ID('StoreRolloutHistory','U') IS NULL
CREATE TABLE StoreRolloutHistory (
    HistoryID       INT IDENTITY(1,1) PRIMARY KEY,
    TrackingID      INT NOT NULL REFERENCES StoreRolloutTracking(TrackingID),
    FromStageID     INT REFERENCES RolloutStages(RolloutStageID),
    ToStageID       INT NOT NULL REFERENCES RolloutStages(RolloutStageID),
    ChangedBy       INT NOT NULL REFERENCES Users(UserID),
    ChangeNote      NVARCHAR(1000),
    ChangedOn       DATETIME DEFAULT GETDATE()
);

-- ============================================================
-- SECTION 10: COMMENTS & ATTACHMENTS (Universal)
-- ============================================================

IF OBJECT_ID('Comments','U') IS NULL
CREATE TABLE Comments (
    CommentID       INT IDENTITY(1,1) PRIMARY KEY,
    EntityType      NVARCHAR(50) NOT NULL,  -- PROJECT/CR/TASK/MEETING/DISCUSSION
    EntityID        INT NOT NULL,
    CommentText     NVARCHAR(MAX) NOT NULL,
    AddedBy         INT NOT NULL REFERENCES Users(UserID),
    AddedOn         DATETIME DEFAULT GETDATE(),
    IsEdited        BIT DEFAULT 0,
    EditedOn        DATETIME,
    ParentCommentID INT   -- for replies
);

IF OBJECT_ID('Attachments','U') IS NULL
CREATE TABLE Attachments (
    AttachmentID    INT IDENTITY(1,1) PRIMARY KEY,
    EntityType      NVARCHAR(50) NOT NULL,
    EntityID        INT NOT NULL,
    FileName        NVARCHAR(300) NOT NULL,
    FilePath        NVARCHAR(500) NOT NULL,
    FileSize        BIGINT,
    ContentType     NVARCHAR(100),
    UploadedBy      INT REFERENCES Users(UserID),
    UploadedOn      DATETIME DEFAULT GETDATE()
);

-- ============================================================
-- SECTION 11: TIME LOGS
-- ============================================================

IF OBJECT_ID('TimeLogs','U') IS NULL
CREATE TABLE TimeLogs (
    TimeLogID       INT IDENTITY(1,1) PRIMARY KEY,
    EntityType      NVARCHAR(50) NOT NULL,   -- CR / TASK / PROJECT
    EntityID        INT NOT NULL,
    UserID          INT NOT NULL REFERENCES Users(UserID),
    LogDate         DATE NOT NULL,
    HoursSpent      DECIMAL(10,2) NOT NULL,
    Activity        NVARCHAR(300),
    Notes           NVARCHAR(1000),
    CreatedOn       DATETIME DEFAULT GETDATE()
);

-- ============================================================
-- SECTION 12: NOTIFICATIONS & AUDIT
-- ============================================================

IF OBJECT_ID('Notifications','U') IS NULL
CREATE TABLE Notifications (
    NotificationID  INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT NOT NULL REFERENCES Users(UserID),
    Title           NVARCHAR(200) NOT NULL,
    Message         NVARCHAR(1000) NOT NULL,
    EntityType      NVARCHAR(50),
    EntityID        INT,
    IsRead          BIT DEFAULT 0,
    ReadOn          DATETIME,
    CreatedOn       DATETIME DEFAULT GETDATE()
);

IF OBJECT_ID('AuditLog','U') IS NULL
CREATE TABLE AuditLog (
    AuditID         INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT REFERENCES Users(UserID),
    Action          NVARCHAR(100) NOT NULL,  -- LOGIN/CREATE/UPDATE/DELETE/WORKFLOW
    EntityType      NVARCHAR(50),
    EntityID        INT,
    OldValue        NVARCHAR(MAX),
    NewValue        NVARCHAR(MAX),
    IPAddress       NVARCHAR(50),
    ActionOn        DATETIME DEFAULT GETDATE()
);

-- ============================================================
-- SECTION 13: SEQUENCE COUNTERS
-- ============================================================

IF OBJECT_ID('SequenceCounters','U') IS NULL
CREATE TABLE SequenceCounters (
    CounterID       INT IDENTITY(1,1) PRIMARY KEY,
    CounterName     NVARCHAR(100) NOT NULL UNIQUE,  -- CR, TASK, MM, DISC, PRJ
    Prefix          NVARCHAR(20) NOT NULL,
    CurrentValue    INT DEFAULT 0,
    YearBased       BIT DEFAULT 1
);

-- ============================================================
-- SECTION 14: SEED DATA
-- ============================================================

-- Departments
INSERT INTO Departments (DepartmentName) VALUES
('Merchandising'),('Operations'),('Supply Chain Management'),('Finance'),
('Marketing'),('Loss Prevention'),('Projects'),('Legal'),('HR/Admin'),('IT');

-- Roles
INSERT INTO Roles (RoleName, Description) VALUES
('Admin',           'Full system access - CIO/AGM level'),
('Project Manager', 'Manages projects, approves CRs, reviews'),
('Developer',       'Software development team members'),
('Tester',          'Testing and QA'),
('MIS Engineer',    'MIS and Automation team'),
('Infra Manager',   'Infrastructure management'),
('Operations',      'Operations support team'),
('Requester',       'Department users who raise requests'),
('Viewer',          'Read-only access');

-- Workflow Types
INSERT INTO WorkflowTypes (TypeCode, TypeName, Description) VALUES
('CR',      'Change Request',    'Standard development change request workflow'),
('TASK',    'Task',             'General task workflow'),
('MM',      'Meeting Minutes',  'Meeting minutes workflow'),
('DISC',    'Discussion',       'Discussion and decision workflow'),
('PARTNER', 'Partner Project',  'External development partner workflow'),
('ROLLOUT', 'Store Rollout',    'Store-wise rollout workflow');

-- CR Workflow Stages
DECLARE @CRID INT = (SELECT WorkflowTypeID FROM WorkflowTypes WHERE TypeCode='CR');
INSERT INTO WorkflowStages (WorkflowTypeID,StageCode,StageName,StageOrder,StageColor,IsInitial,IsFinal,SLAHours) VALUES
(@CRID,'CR_RECEIVED',          'Requirement Received',                  1, '#17a2b8',1,0, NULL),
(@CRID,'CR_PREPARED',          'Change Request Prepared',               2, '#6f42c1',0,0, 24),
(@CRID,'CR_WAITING_APPROVAL',  'Change Request Waiting for Approval',   3, '#fd7e14',0,0, 48),
(@CRID,'CR_APPROVED',          'Change Request Approved',               4, '#20c997',0,0, NULL),
(@CRID,'CR_ASSIGNED_DEV',      'Assigned for Development',              5, '#007bff',0,0, NULL),
(@CRID,'CR_DEV_STARTED',       'Development Started',                   6, '#0056b3',0,0, NULL),
(@CRID,'CR_DEV_COMPLETED',     'Development Completed',                 7, '#28a745',0,0, NULL),
(@CRID,'CR_DEV_HOLD',          'Development on Hold',                   8, '#dc3545',0,0, NULL),
(@CRID,'CR_TESTING',           'Released for Testing',                  9, '#ffc107',0,0, NULL),
(@CRID,'CR_BUGS_FOUND',        'Testing Completed - Bugs Found',        10,'#e83e8c',0,0, NULL),
(@CRID,'CR_PM_REVIEW',         'Assigned for Review to PM',             11,'#6c757d',0,0, 24),
(@CRID,'CR_BUGS_ASSIGNED',     'Bugs/Enhancements Assigned for Fixes',  12,'#fd7e14',0,0, NULL),
(@CRID,'CR_BUGS_FIXED',        'Bugs/Enhancements Fixed',               13,'#20c997',0,0, NULL),
(@CRID,'CR_RETEST',            'Reassigned for Testing',                14,'#ffc107',0,0, NULL),
(@CRID,'CR_TEST_DONE',         'Testing Completed',                     15,'#28a745',0,0, NULL),
(@CRID,'CR_PM_REVIEW_DONE',    'PM Review Completed',                   16,'#17a2b8',0,0, NULL),
(@CRID,'CR_PILOT_READY',       'Ready for Pilot',                       17,'#6f42c1',0,0, NULL),
(@CRID,'CR_PILOT_PROGRESS',    'Pilot in Progress',                     18,'#fd7e14',0,0, NULL),
(@CRID,'CR_PILOT_DONE',        'Pilot Completed',                       19,'#20c997',0,0, NULL),
(@CRID,'CR_GOLIVE_REVIEW',     'Review in Progress for GoLive',         20,'#007bff',0,0, NULL),
(@CRID,'CR_TRAINING_DONE',     'Training Completed',                    21,'#28a745',0,0, NULL),
(@CRID,'CR_MANUAL_READY',      'User Manual Ready',                     22,'#17a2b8',0,0, NULL),
(@CRID,'CR_TECH_DOC_SENT',     'Technical Document Sent to Core Team',  23,'#6f42c1',0,0, NULL),
(@CRID,'CR_ROLLOUT_STARTED',   'Rollout Started',                       24,'#fd7e14',0,0, NULL),
(@CRID,'CR_ROLLOUT_DONE',      'Rollout Completed',                     25,'#28a745',0,1, NULL);

-- Task Workflow Stages
DECLARE @TID INT = (SELECT WorkflowTypeID FROM WorkflowTypes WHERE TypeCode='TASK');
INSERT INTO WorkflowStages (WorkflowTypeID,StageCode,StageName,StageOrder,StageColor,IsInitial,IsFinal) VALUES
(@TID,'TASK_OPEN',       'Open',          1,'#17a2b8',1,0),
(@TID,'TASK_ASSIGNED',   'Assigned',      2,'#007bff',0,0),
(@TID,'TASK_PROGRESS',   'In Progress',   3,'#fd7e14',0,0),
(@TID,'TASK_REVIEW',     'Under Review',  4,'#6f42c1',0,0),
(@TID,'TASK_HOLD',       'On Hold',       5,'#dc3545',0,0),
(@TID,'TASK_DONE',       'Completed',     6,'#28a745',0,1),
(@TID,'TASK_CANCELLED',  'Cancelled',     7,'#6c757d',0,1);

-- Meeting Minutes Workflow
DECLARE @MID INT = (SELECT WorkflowTypeID FROM WorkflowTypes WHERE TypeCode='MM');
INSERT INTO WorkflowStages (WorkflowTypeID,StageCode,StageName,StageOrder,StageColor,IsInitial,IsFinal) VALUES
(@MID,'MM_DRAFT',        'Draft',                    1,'#6c757d',1,0),
(@MID,'MM_CIRCULATED',   'Circulated',               2,'#17a2b8',0,0),
(@MID,'MM_REVIEWED',     'Reviewed',                 3,'#6f42c1',0,0),
(@MID,'MM_ACTIONS_ASSIGNED','Actions Assigned',      4,'#fd7e14',0,0),
(@MID,'MM_CLOSED',       'Closed',                   5,'#28a745',0,1);

-- Discussion Workflow
DECLARE @DID INT = (SELECT WorkflowTypeID FROM WorkflowTypes WHERE TypeCode='DISC');
INSERT INTO WorkflowStages (WorkflowTypeID,StageCode,StageName,StageOrder,StageColor,IsInitial,IsFinal) VALUES
(@DID,'DISC_OPEN',       'Open',              1,'#17a2b8',1,0),
(@DID,'DISC_DISCUSSING', 'Under Discussion',  2,'#fd7e14',0,0),
(@DID,'DISC_RESOLVED',   'Resolved',          3,'#28a745',0,0),
(@DID,'DISC_CLOSED',     'Closed',            4,'#6c757d',0,1);

-- Rollout Stages
INSERT INTO RolloutStages (StageCode,StageName,StageOrder,StageColor,IsFinal) VALUES
('NOT_STARTED',   'Not Started',           1,'#6c757d',0),
('SCHEDULED',     'Scheduled',             2,'#17a2b8',0),
('TRAINING',      'Training in Progress',  3,'#fd7e14',0),
('TRAINING_DONE', 'Training Completed',    4,'#ffc107',0),
('PILOT',         'Pilot in Progress',     5,'#6f42c1',0),
('PILOT_DONE',    'Pilot Completed',       6,'#20c997',0),
('GOLIVE_REVIEW', 'GoLive Review',         7,'#007bff',0),
('ROLLED_OUT',    'Rolled Out',            8,'#28a745',1);

-- Sequence Counters
INSERT INTO SequenceCounters (CounterName, Prefix, CurrentValue, YearBased) VALUES
('CR',   'CR',   0, 1),
('TASK', 'TSK',  0, 1),
('MM',   'MM',   0, 1),
('DISC', 'DISC', 0, 1),
('PRJ',  'PRJ',  0, 1);

-- Admin user (Password: Admin@123)
-- SHA256 of "Admin@123" + salt "RITSALT2024"
INSERT INTO Users (Username, PasswordHash, PasswordSalt, FullName, Email, Designation, DepartmentID, WorkLocation, IsActive)
VALUES (
    'admin',
    'D4A72D1AC49A7B2A8B4748DC7A2B64D5F0C4B6B2D5E1A0C3F8B2D4E6A9C1E3F5',  -- placeholder, app generates proper hash
    'RITSALT2024',
    'System Administrator',
    'admin@retailit.local',
    'CIO',
    10, -- IT Department
    'Office',
    1
);

INSERT INTO UserRoles (UserID, RoleID)
VALUES (1, 1);  -- admin gets Admin role

-- Sample 145 stores
DECLARE @i INT = 1;
DECLARE @regions TABLE (RegionName NVARCHAR(50), ZoneName NVARCHAR(50), CityName NVARCHAR(50), StateName NVARCHAR(50));
INSERT INTO @regions VALUES
('North','Zone-A','Delhi','Delhi'),('North','Zone-A','Noida','Uttar Pradesh'),
('North','Zone-A','Gurgaon','Haryana'),('North','Zone-B','Jaipur','Rajasthan'),
('North','Zone-B','Chandigarh','Punjab'),('West','Zone-C','Mumbai','Maharashtra'),
('West','Zone-C','Pune','Maharashtra'),('West','Zone-D','Ahmedabad','Gujarat'),
('West','Zone-D','Surat','Gujarat'),('South','Zone-E','Bangalore','Karnataka'),
('South','Zone-E','Chennai','Tamil Nadu'),('South','Zone-F','Hyderabad','Telangana'),
('South','Zone-F','Kochi','Kerala'),('East','Zone-G','Kolkata','West Bengal'),
('East','Zone-G','Bhubaneswar','Odisha'),('East','Zone-H','Patna','Bihar'),
('Central','Zone-I','Bhopal','Madhya Pradesh'),('Central','Zone-I','Nagpur','Maharashtra');

WHILE @i <= 145
BEGIN
    DECLARE @r INT = ((@i - 1) % 18) + 1;
    DECLARE @reg NVARCHAR(50), @zon NVARCHAR(50), @cty NVARCHAR(50), @sta NVARCHAR(50);
    SELECT TOP 1 @reg=RegionName, @zon=ZoneName, @cty=CityName, @sta=StateName
    FROM (SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn, * FROM @regions) t
    WHERE rn = @r;

    INSERT INTO Stores (StoreCode, StoreName, StoreRegion, StoreZone, StoreCity, StoreState, IsActive)
    VALUES (
        'STR' + RIGHT('000' + CAST(@i AS NVARCHAR(3)), 3),
        @cty + ' Store - ' + RIGHT('000' + CAST(@i AS NVARCHAR(3)), 3),
        @reg, @zon, @cty, @sta, 1
    );
    SET @i = @i + 1;
END;

PRINT 'Schema created successfully. Total stores: ' + CAST(@@ROWCOUNT AS NVARCHAR);
GO

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

-- Get next sequence number
IF OBJECT_ID('sp_GetNextSequence','P') IS NOT NULL DROP PROC sp_GetNextSequence;
GO
CREATE PROCEDURE sp_GetNextSequence
    @CounterName NVARCHAR(100),
    @NextNumber  NVARCHAR(50) OUTPUT
AS BEGIN
    DECLARE @prefix NVARCHAR(20), @val INT, @year INT;
    SET @year = YEAR(GETDATE());
    UPDATE SequenceCounters SET CurrentValue = CurrentValue + 1 WHERE CounterName = @CounterName;
    SELECT @prefix = Prefix, @val = CurrentValue FROM SequenceCounters WHERE CounterName = @CounterName;
    SET @NextNumber = @prefix + '-' + CAST(@year AS NVARCHAR(4)) + '-' + RIGHT('0000' + CAST(@val AS NVARCHAR(4)), 4);
END;
GO

-- Dashboard summary
IF OBJECT_ID('sp_GetDashboardSummary','P') IS NOT NULL DROP PROC sp_GetDashboardSummary;
GO
CREATE PROCEDURE sp_GetDashboardSummary @UserID INT
AS BEGIN
    -- CR counts by stage group
    SELECT 'OpenCRs'     AS Metric, COUNT(*) AS Value FROM ChangeRequests cr
        JOIN WorkflowStages ws ON cr.CurrentStageID=ws.StageID WHERE ws.IsFinal=0 AND cr.IsActive=1
    UNION ALL
    SELECT 'MyTasks',   COUNT(*) FROM Tasks WHERE AssignedTo=@UserID AND IsActive=1
        AND CurrentStageID NOT IN (SELECT StageID FROM WorkflowStages WHERE IsFinal=1)
    UNION ALL
    SELECT 'OpenMeetings', COUNT(*) FROM Meetings WHERE IsActive=1
        AND CurrentStageID NOT IN (SELECT StageID FROM WorkflowStages WHERE IsFinal=1)
    UNION ALL
    SELECT 'OpenDiscussions', COUNT(*) FROM Discussions WHERE IsActive=1
        AND CurrentStageID NOT IN (SELECT StageID FROM WorkflowStages WHERE IsFinal=1)
    UNION ALL
    SELECT 'OverdueTasks', COUNT(*) FROM Tasks
        WHERE AssignedTo=@UserID AND DueDate < CAST(GETDATE() AS DATE) AND IsActive=1
        AND CurrentStageID NOT IN (SELECT StageID FROM WorkflowStages WHERE IsFinal=1);
END;
GO
