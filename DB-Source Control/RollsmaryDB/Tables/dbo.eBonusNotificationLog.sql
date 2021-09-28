CREATE TABLE [dbo].[eBonusNotificationLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBonusNot__wCurD__0234CF11] DEFAULT ([dbo].[fnUTC8Now]()),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBonusNot__wYearMth] DEFAULT (''),
[wDate] [date] NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSoleRollingHKD] [numeric] (22, 4) NULL,
[wLineRollingHKD] [numeric] (22, 4) NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBonusNotificationLog] ADD CONSTRAINT [PK__eBonusNo__FFEE745159995F17] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'POINTS,ROOM,AIRTICKET,LONGROOM,POINTS50K,POINTS100K,POINTS150K,POINTS200K,POINTS300K', 'SCHEMA', N'dbo', 'TABLE', N'eBonusNotificationLog', 'COLUMN', N'wType'
GO
