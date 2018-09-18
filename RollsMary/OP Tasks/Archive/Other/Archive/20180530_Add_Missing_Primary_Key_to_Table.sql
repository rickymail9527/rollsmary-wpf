USE [RollsMary]
GO

-------------------------------------------------
ALTER TABLE dbo.eChipIntTmp_Dtl ALTER COLUMN wPeriod char(6) not null
ALTER TABLE dbo.eChipIntTmp_Dtl ALTER COLUMN wAgentCodeIn varchar(14) not null
ALTER TABLE dbo.eChipIntTmp_Dtl ALTER COLUMN wDate date not null
ALTER TABLE dbo.eChipIntTmp_Dtl ALTER COLUMN wLocationGrp varchar(15) not null
ALTER TABLE dbo.eChipIntTmp_Dtl ALTER COLUMN wCurrCode varchar(3) not null

/****** Object:  Index [PI_eChipIntTmp_Dtl01]    Script Date: 25/5/2018 17:10:14 ******/
DROP INDEX [PI_eChipIntTmp_Dtl01] ON [dbo].[eChipIntTmp_Dtl] WITH ( ONLINE = OFF )
GO

/****** Object:  Index [PK_eChipIntTmp_Dtl]    Script Date: 25/5/2018 17:10:02 ******/
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ADD  CONSTRAINT [PK_eChipIntTmp_Dtl] PRIMARY KEY NONCLUSTERED 
(
	[wPeriod] ASC,
	[wAgentCodeIn] ASC,
	[wDate] ASC,
	[wLocationGrp] ASC,
	[wCurrCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_IFG]
GO

-------------------------------------------------
/****** Object:  Index [PK_eIpadCrashLog]    Script Date: 25/5/2018 17:14:22 ******/
ALTER TABLE [dbo].[eIpadCrashLog] ADD  CONSTRAINT [PK_eIpadCrashLog] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_DFG]
GO

-------------------------------------------------
/****** Object:  Index [PK_eCreditTranPreset]    Script Date: 25/5/2018 17:17:52 ******/
ALTER TABLE [dbo].[eCreditTranPreset] ADD  CONSTRAINT [PK_eCreditTranPreset] PRIMARY KEY NONCLUSTERED 
(
	[RowID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_IFG]
GO

-------------------------------------------------
/****** Object:  Index [PK_eCustWinLossReading]    Script Date: 25/5/2018 17:32:46 ******/
ALTER TABLE [dbo].[eCustWinLossReading] ADD  CONSTRAINT [PK_eCustWinLossReading] PRIMARY KEY NONCLUSTERED 
(
	[RowID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_IFG]
GO

-------------------------------------------------
DROP INDEX [CI_Type_ProcessName] ON [dbo].[eSysRetryProcessDone] WITH ( ONLINE = OFF )
GO

ALTER TABLE dbo.eSysRetryProcessDone ALTER COLUMN wType varchar(15) not null
ALTER TABLE dbo.eSysRetryProcessDone ALTER COLUMN wCurDateTime datetime2 not null

/****** Object:  Index [PK_eSysRetryProcessDone]    Script Date: 25/5/2018 17:47:40 ******/
ALTER TABLE [dbo].[eSysRetryProcessDone] ADD  CONSTRAINT [PK_eSysRetryProcessDone] PRIMARY KEY NONCLUSTERED 
(
	[wCurDateTime] ASC,
	[wType] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_IFG]
GO

/****** Object:  Index [CI_Type_ProcessName]    Script Date: 28/5/2018 16:07:19 ******/
CREATE CLUSTERED INDEX [CI_Type_ProcessName] ON [dbo].[eSysRetryProcessDone]
(
	[wType] ASC,
	[wProcessName] ASC,
	[wCurDateTime] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-------------------------------------------------
/****** Object:  Index [PK_eTargetRolling]    Script Date: 25/5/2018 17:59:53 ******/
ALTER TABLE [dbo].[eTargetRolling] ADD  CONSTRAINT [PK_eTargetRolling] PRIMARY KEY CLUSTERED 
(
	[RowID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

-------------------------------------------------
/****** Object:  Index [PK_mCompanyLineGrpSet]    Script Date: 25/5/2018 18:00:49 ******/
ALTER TABLE [dbo].[mCompanyLineGrpSet] ADD  CONSTRAINT [PK_mCompanyLineGrpSet] PRIMARY KEY CLUSTERED 
(
	[RowID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_DFG]
GO



/*

/*
Run this script on:

        192.201.200.20,49530.Rollsmary_lab    -  This database will be modified

to synchronize it with:

        V2-DB01.RollsMary

You are recommended to back up your database before running this script

Script created by SQL Compare version 11.6.11 from Red Gate Software Ltd at 30/5/2018 11:13:04

*/
SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
PRINT N'Dropping index [PI_eChipIntTmp_Dtl01] from [dbo].[eChipIntTmp_Dtl]'
GO
DROP INDEX [PI_eChipIntTmp_Dtl01] ON [dbo].[eChipIntTmp_Dtl]
GO
PRINT N'Dropping index [CI_Type_ProcessName] from [dbo].[eSysRetryProcessDone]'
GO
DROP INDEX [CI_Type_ProcessName] ON [dbo].[eSysRetryProcessDone]
GO
PRINT N'Altering [dbo].[eChipIntTmp_Dtl]'
GO
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ALTER COLUMN [wPeriod] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
GO
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ALTER COLUMN [wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
GO
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ALTER COLUMN [wDate] [date] NOT NULL
GO
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ALTER COLUMN [wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
GO
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ALTER COLUMN [wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
GO
PRINT N'Creating primary key [PK_eChipIntTmp_Dtl] on [dbo].[eChipIntTmp_Dtl]'
GO
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ADD CONSTRAINT [PK_eChipIntTmp_Dtl] PRIMARY KEY NONCLUSTERED  ([wPeriod], [wAgentCodeIn], [wDate], [wLocationGrp], [wCurrCode])
GO
PRINT N'Altering [dbo].[eSysRetryProcessDone]'
GO
ALTER TABLE [dbo].[eSysRetryProcessDone] ALTER COLUMN [wCurDateTime] [datetime2] NOT NULL
GO
PRINT N'Creating index [CI_Type_ProcessName] on [dbo].[eSysRetryProcessDone]'
GO
CREATE CLUSTERED INDEX [CI_Type_ProcessName] ON [dbo].[eSysRetryProcessDone] ([wType], [wProcessName], [wCurDateTime])
GO
PRINT N'Creating primary key [PK_eSysRetryProcessDone] on [dbo].[eSysRetryProcessDone]'
GO
ALTER TABLE [dbo].[eSysRetryProcessDone] ADD CONSTRAINT [PK_eSysRetryProcessDone] PRIMARY KEY NONCLUSTERED  ([wCurDateTime], [wType])
GO
PRINT N'Creating primary key [PK_eIpadCrashLog] on [dbo].[eIpadCrashLog]'
GO
ALTER TABLE [dbo].[eIpadCrashLog] ADD CONSTRAINT [PK_eIpadCrashLog] PRIMARY KEY CLUSTERED  ([ID])
GO
PRINT N'Creating primary key [PK_eTargetRolling] on [dbo].[eTargetRolling]'
GO
ALTER TABLE [dbo].[eTargetRolling] ADD CONSTRAINT [PK_eTargetRolling] PRIMARY KEY CLUSTERED  ([RowID])
GO
PRINT N'Creating primary key [PK_eCreditTranPreset] on [dbo].[eCreditTranPreset]'
GO
ALTER TABLE [dbo].[eCreditTranPreset] ADD CONSTRAINT [PK_eCreditTranPreset] PRIMARY KEY NONCLUSTERED  ([RowID])
GO
PRINT N'Creating primary key [PK_eCustWinLossReading] on [dbo].[eCustWinLossReading]'
GO
ALTER TABLE [dbo].[eCustWinLossReading] ADD CONSTRAINT [PK_eCustWinLossReading] PRIMARY KEY NONCLUSTERED  ([RowID])
GO

*/