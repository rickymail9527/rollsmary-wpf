CREATE TABLE [dbo].[OCRResultLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DocumentRID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Name] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[EName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[BirthDate] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Address] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IDCardType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Nationality] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Marital] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[BloodType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IDIssueDate] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IDExpireDate] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[OCRResultLog] ADD CONSTRAINT [PK_OCRResultLog] PRIMARY KEY CLUSTERED ([RowID])
GO
