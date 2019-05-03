CREATE TABLE [dbo].[eBonusPoints]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBonusPoi__wCurD__21E0EDE6] DEFAULT ([dbo].[fnUTC8Now]()),
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineRolling] [numeric] (22, 4) NOT NULL,
[wPoints] [numeric] (18, 4) NOT NULL,
[wExpired] [int] NOT NULL,
[wRemark] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBonusPoi__wUpdD__22D5121F] DEFAULT ([dbo].[fnUTC8Now]()),
[wSettlePoints] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBonusPoi__wSett__48EFCE0F] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eBonusPoints] ADD CONSTRAINT [PK_eBonusPoints] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
