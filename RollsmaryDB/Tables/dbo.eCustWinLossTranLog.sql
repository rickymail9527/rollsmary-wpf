CREATE TABLE [dbo].[eCustWinLossTranLog]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NOT NULL,
[wStep] [int] NULL,
[wOperationType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wAgentStaffName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeatType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eCustWinLossTranLog_wSeatType] DEFAULT ('SIT'),
[wSeatID] [int] NULL,
[wOccupiedTable] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eCustWinLossTranLog_wOccupiedTable] DEFAULT ('N'),
[wCapitalRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLeaveRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLikeRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOperateType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFollowBy] [bigint] NULL,
[wPendingFollowBy] [bigint] NULL,
[wTableFollowBy] [bigint] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCustWinL__wUpdD__0EF3A464] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentNickName] [nvarchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWinLoss_IPad] [numeric] (18, 4) NULL,
[wStatus_IPad] [nchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEndTime_IPad] [datetime2] NULL,
[wRemark_IPad] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalRemark_IPad] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLeaveRemark_IPad] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayRatio] [numeric] (18, 4) NULL,
[wTopAmt] [numeric] (18, 4) NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStartTime] [datetime2] NULL,
[wEndTime] [datetime2] NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWinLoss] [numeric] (18, 4) NULL,
[wRollingAmt] [numeric] (18, 4) NULL,
[wRefNoBPlay] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustWinLossTranLog] ADD CONSTRAINT [PK_eCustWinLossTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'包枱 ( Y or N )', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTranLog', 'COLUMN', N'wOccupiedTable'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Seat Type (坐, 企, etc ....)', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossTranLog', 'COLUMN', N'wSeatType'
GO
