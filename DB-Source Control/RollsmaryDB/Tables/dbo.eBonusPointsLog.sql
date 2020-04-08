CREATE TABLE [dbo].[eBonusPointsLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBatchNo] [bigint] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBonusPoi__wCurD__23C93658] DEFAULT ([dbo].[fnUTC8Now]()),
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineRolling] [numeric] (22, 4) NOT NULL,
[wPoints] [numeric] (18, 4) NOT NULL,
[wReceive] [numeric] (18, 4) NOT NULL,
[wSubReceive] [numeric] (18, 4) NOT NULL,
[wExpired] [int] NOT NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBonusPoi__wUpdD__24BD5A91] DEFAULT ([dbo].[fnUTC8Now]()),
[wApproveBy] [bigint] NULL,
[wApproveDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBonusPoi__wStat__49E3F248] DEFAULT ('N'),
[wSMSStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBonusPoi__wSMSS__4AD81681] DEFAULT ('N'),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBonusPoi__wIsVo__4BCC3ABA] DEFAULT ('N'),
[wRemark] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRealReceive] [numeric] (18, 4) NULL,
[wRolling] [numeric] (22, 4) NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eBonusPointsLog] ADD CONSTRAINT [PK_eBonusPointsLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
