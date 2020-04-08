CREATE TABLE [dbo].[eBonusPointsLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBatchNo] [bigint] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBonusPoi__wCurD__7ADDC60C] DEFAULT ([dbo].[fnUTC8Now]()),
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineRolling] [numeric] (22, 4) NOT NULL,
[wPoints] [numeric] (18, 4) NOT NULL,
[wReceive] [numeric] (18, 4) NOT NULL,
[wSubReceive] [numeric] (18, 4) NOT NULL,
[wExpired] [int] NOT NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBonusPoi__wUpdD__7BD1EA45] DEFAULT ([dbo].[fnUTC8Now]()),
[wApproveBy] [bigint] NULL,
[wApproveDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBonusPoi__wStat__7CC60E7E] DEFAULT ('N'),
[wSMSStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBonusPoi__wSMSS__7DBA32B7] DEFAULT ('N'),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBonusPoi__wIsVo__7EAE56F0] DEFAULT ('N'),
[wRemark] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRealReceive] [numeric] (18, 4) NULL,
[wRolling] [numeric] (22, 4) NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBonusPointsLog] ADD CONSTRAINT [PK_eBonusPointsLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
