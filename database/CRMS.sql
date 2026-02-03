/* =========================================
   CRM SYSTEM - SQL SERVER 2025 FULL SCHEMA
========================================= */

IF DB_ID('CRM_System') IS NOT NULL
BEGIN
    ALTER DATABASE CRM_System SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE CRM_System;
END
GO

CREATE DATABASE CRM_System;
GO

USE CRM_System;
GO

/* ========== USER & ROLE ========== */

CREATE TABLE Users (
    UserId INT IDENTITY PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    FullName NVARCHAR(100),
    Phone NVARCHAR(20),
    Status NVARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (Status IN ('active','inactive','locked')),
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME(),
    LastLoginAt DATETIME2
);

CREATE TABLE Roles (
    RoleId INT IDENTITY PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(255),
    CreatedAt DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE UserRoles (
    UserId INT NOT NULL,
    RoleId INT NOT NULL,
    AssignedAt DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT PK_UserRoles PRIMARY KEY (UserId, RoleId),
    CONSTRAINT FK_UserRoles_User FOREIGN KEY (UserId) REFERENCES Users(UserId),
    CONSTRAINT FK_UserRoles_Role FOREIGN KEY (RoleId) REFERENCES Roles(RoleId)
);

/* ========== CAMPAIGN & LEAD ========== */

CREATE TABLE Campaigns (
    CampaignId INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(MAX),
    Budget DECIMAL(15,2),
    StartDate DATE,
    EndDate DATE,
    Channel NVARCHAR(50),
    Status NVARCHAR(20) DEFAULT 'draft'
        CHECK (Status IN ('draft','active','paused','completed')),
    CreatedBy INT,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserId)
);

CREATE TABLE Leads (
    LeadId INT IDENTITY PRIMARY KEY,
    FullName NVARCHAR(100),
    Email NVARCHAR(100),
    Phone NVARCHAR(20),
    CompanyName NVARCHAR(100),
    Interest NVARCHAR(255),
    Source NVARCHAR(50),
    Status NVARCHAR(20) DEFAULT 'new'
        CHECK (Status IN ('new','contacted','qualified','converted','lost')),
    CampaignId INT,
    AssignedTo INT,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (CampaignId) REFERENCES Campaigns(CampaignId),
    FOREIGN KEY (AssignedTo) REFERENCES Users(UserId)
);

CREATE TABLE CampaignLeads (
    CampaignId INT,
    LeadId INT,
    JoinedAt DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT PK_CampaignLeads PRIMARY KEY (CampaignId, LeadId),
    FOREIGN KEY (CampaignId) REFERENCES Campaigns(CampaignId),
    FOREIGN KEY (LeadId) REFERENCES Leads(LeadId)
);

CREATE TABLE CampaignReports (
    ReportId INT IDENTITY PRIMARY KEY,
    CampaignId INT UNIQUE,
    TotalLead INT DEFAULT 0,
    QualifiedLead INT DEFAULT 0,
    ConvertedLead INT DEFAULT 0,
    CostPerLead DECIMAL(10,2),
    ROI DECIMAL(6,2),
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (CampaignId) REFERENCES Campaigns(CampaignId)
);

/* ========== SALES ========== */

CREATE TABLE Deals (
    DealId INT IDENTITY PRIMARY KEY,
    LeadId INT,
    DealName NVARCHAR(100),
    ExpectedValue DECIMAL(15,2),
    ActualValue DECIMAL(15,2),
    Stage NVARCHAR(20)
        CHECK (Stage IN ('prospect','proposal','negotiation','won','lost')),
    Probability INT CHECK (Probability BETWEEN 0 AND 100),
    ExpectedCloseDate DATE,
    OwnerId INT,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (LeadId) REFERENCES Leads(LeadId),
    FOREIGN KEY (OwnerId) REFERENCES Users(UserId)
);

CREATE TABLE Products (
    ProductId INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100),
    SKU NVARCHAR(50),
    Price DECIMAL(15,2),
    Description NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'active'
        CHECK (Status IN ('active','inactive')),
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE DealProducts (
    DealId INT,
    ProductId INT,
    Quantity INT DEFAULT 1 CHECK (Quantity > 0),
    UnitPrice DECIMAL(15,2),
    Discount DECIMAL(5,2) DEFAULT 0,
    TotalPrice DECIMAL(15,2),
    CONSTRAINT PK_DealProducts PRIMARY KEY (DealId, ProductId),
    FOREIGN KEY (DealId) REFERENCES Deals(DealId),
    FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);

/* ========== CATEGORY ========== */

CREATE TABLE Categories (
    CategoryId INT IDENTITY PRIMARY KEY,
    CategoryName NVARCHAR(100),
    Description NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'active'
        CHECK (Status IN ('active','inactive')),
    CreatedAt DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE CategoryProducts (
    CategoryId INT,
    ProductId INT,
    CONSTRAINT PK_CategoryProducts PRIMARY KEY (CategoryId, ProductId),
    FOREIGN KEY (CategoryId) REFERENCES Categories(CategoryId),
    FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);

/* ========== CUSTOMER ========== */

CREATE TABLE Customers (
    CustomerId INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100),
    Industry NVARCHAR(100),
    CompanySize NVARCHAR(50),
    Address NVARCHAR(255),
    Phone NVARCHAR(20),
    Email NVARCHAR(100),
    Status NVARCHAR(20) DEFAULT 'active'
        CHECK (Status IN ('active','churned','potential')),
    OwnerId INT,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (OwnerId) REFERENCES Users(UserId)
);

CREATE TABLE CustomerSegments (
    SegmentId INT IDENTITY PRIMARY KEY,
    SegmentName NVARCHAR(50),
    Description NVARCHAR(MAX)
);

CREATE TABLE CustomerSegmentMap (
    CustomerId INT,
    SegmentId INT,
    AssignedAt DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT PK_CustomerSegmentMap PRIMARY KEY (CustomerId, SegmentId),
    FOREIGN KEY (CustomerId) REFERENCES Customers(CustomerId),
    FOREIGN KEY (SegmentId) REFERENCES CustomerSegments(SegmentId)
);

/* ========== ACTIVITY & TASK ========== */

CREATE TABLE Activities (
    ActivityId INT IDENTITY PRIMARY KEY,
    RelatedType NVARCHAR(20)
        CHECK (RelatedType IN ('lead','deal','customer')),
    RelatedId INT,
    ActivityType NVARCHAR(20)
        CHECK (ActivityType IN ('call','meeting','email')),
    Subject NVARCHAR(100),
    Description NVARCHAR(MAX),
    CreatedBy INT,
    ActivityDate DATETIME2,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserId)
);

CREATE TABLE Tasks (
    TaskId INT IDENTITY PRIMARY KEY,
    Title NVARCHAR(100),
    Description NVARCHAR(MAX),
    RelatedType NVARCHAR(20)
        CHECK (RelatedType IN ('lead','deal','customer')),
    RelatedId INT,
    AssignedTo INT,
    Priority NVARCHAR(10) DEFAULT 'medium'
        CHECK (Priority IN ('low','medium','high')),
    Status NVARCHAR(20) DEFAULT 'open'
        CHECK (Status IN ('open','in_progress','completed','canceled')),
    DueDate DATE,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (AssignedTo) REFERENCES Users(UserId)
);

/* ========== NOTIFICATION ========== */

CREATE TABLE Notifications (
    NotificationId INT IDENTITY PRIMARY KEY,
    UserId INT,
    Title NVARCHAR(100),
    Content NVARCHAR(MAX),
    Type NVARCHAR(20)
        CHECK (Type IN ('system','task','deal')),
    IsRead BIT DEFAULT 0,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (UserId) REFERENCES Users(UserId)
);

/* ========== SUPPORT ========== */

CREATE TABLE Tickets (
    TicketId INT IDENTITY PRIMARY KEY,
    CustomerId INT,
    Subject NVARCHAR(100),
    Description NVARCHAR(MAX),
    Priority NVARCHAR(10)
        CHECK (Priority IN ('low','medium','high','urgent')),
    Status NVARCHAR(20)
        CHECK (Status IN ('open','in_progress','resolved','closed')),
    AssignedTo INT,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (CustomerId) REFERENCES Customers(CustomerId),
    FOREIGN KEY (AssignedTo) REFERENCES Users(UserId)
);

CREATE TABLE Feedbacks (
    FeedbackId INT IDENTITY PRIMARY KEY,
    TicketId INT UNIQUE,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    Comment NVARCHAR(MAX),
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    FOREIGN KEY (TicketId) REFERENCES Tickets(TicketId)
);

CREATE TABLE ServiceReports (
    ReportId INT IDENTITY PRIMARY KEY,
    ReportDate DATE,
    TotalTicket INT,
    ResolvedTicket INT,
    AvgResponseTime DECIMAL(10,2),
    AvgResolutionTime DECIMAL(10,2),
    CreatedAt DATETIME2 DEFAULT SYSDATETIME()
);
