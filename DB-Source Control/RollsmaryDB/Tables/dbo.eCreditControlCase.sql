CREATE TABLE [dbo].[eCreditControlCase]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__27BB597B] DEFAULT ([dbo].[fnUTC8Now]()),
[wCloseDateTime] [datetime2] NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wStat__28AF7DB4] DEFAULT ('Y')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCreditControlCase] ADD CONSTRAINT [PK__eCreditC__FFEE7451CB939029] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlCase01] ON [dbo].[eCreditControlCase] ([wStatus], [wRefNo]) INCLUDE ([wAgentCodeIn]) ON [OLTP_DFG]
GO
