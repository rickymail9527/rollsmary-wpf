CREATE TABLE [dbo].[mFunction_backup]
(
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParentCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mFunction_backup_wParentCd] DEFAULT (''),
[wNamespace] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mFunction_backup_wNamespace] DEFAULT (''),
[wActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mFunction_backup_wStatus] DEFAULT ('N'),
[wDllName] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mFunction_backup_wDllName] DEFAULT (''),
[wSort] [int] NOT NULL,
[wChkStaffCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction_backup__wChkS__17B8652E] DEFAULT ('N'),
[wChkActionCode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction_backup__wChkA__18AC8967] DEFAULT ('N'),
[wChkAuthStaffCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction_backup__wChkA__19A0ADA0] DEFAULT ('N'),
[wChkAuthActionCode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction_backup__wChkA__1A94D1D9] DEFAULT ('N'),
[wChkIVR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction_backup__wChkI__1B88F612] DEFAULT ('N'),
[wIsKeepLog] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction_backup__wIsKe__1C7D1A4B] DEFAULT ('N'),
[wReqAgentLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction_backup__wReqA__1D713E84] DEFAULT ('N'),
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mFunction_backup_wDesc] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[mFunction_backup] ADD CONSTRAINT [PK_mFunction_backup] PRIMARY KEY CLUSTERED ([wFunctionCd], [wActionType])
GO
