CREATE TABLE [dbo].[eCreditControlCase]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__7FC276BA] DEFAULT ([dbo].[fnUTC8Now]()),
[wCloseDateTime] [datetime2] NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wStat__0798A2AC] DEFAULT ('Y')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditControlCase] ADD CONSTRAINT [PK__eCreditC__FFEE74514B95B4E8] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlCase01] ON [dbo].[eCreditControlCase] ([wStatus], [wRefNo]) INCLUDE ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlCase', 'COLUMN', N'wStatus'
GO
