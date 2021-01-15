CREATE TABLE [dbo].[eCreditControl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocation] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTaskName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTaskDesc] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wResponse] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCreditCo__wUpdD__77623AE3] DEFAULT ([dbo].[fnUTC8Now]()),
[wFollowDate] [date] NULL,
[wDelayCount] [int] NULL,
[wRemind] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPaymentMethod] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPaymentRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIOUHistory] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHoldCommission] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditCo__wHold__78565F1C] DEFAULT ('N'),
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCreditControl] ADD CONSTRAINT [PK_eCreditControl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
