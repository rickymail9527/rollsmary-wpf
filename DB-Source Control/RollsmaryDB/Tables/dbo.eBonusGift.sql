CREATE TABLE [dbo].[eBonusGift]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBonusGif__wCurD__102DE8AD] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChecked] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBonusGif__wChec__11220CE6] DEFAULT ('N'),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBonusGif__wUpdD__1216311F] DEFAULT ([dbo].[fnUTC8Now]()),
[wRollingToday] [numeric] (22, 4) NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBonusGift] ADD CONSTRAINT [PK_eBonisGift] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'POINTS/ROOM/AIRTICKET/MONTHROOM', 'SCHEMA', N'dbo', 'TABLE', N'eBonusGift', 'COLUMN', N'wType'
GO
