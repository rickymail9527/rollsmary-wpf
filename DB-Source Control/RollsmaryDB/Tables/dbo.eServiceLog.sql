CREATE TABLE [dbo].[eServiceLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wProcessName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTryRun] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStartDateTime] [datetime2] NULL,
[wEndDateTime] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eServiceLog_wAgentCodeIn] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eServiceLog] ADD CONSTRAINT [PK_eSettleTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eServiceLog01] ON [dbo].[eServiceLog] ([wProcessName], [wAgentCodeIn], [wLocationGrp], [wYearMth], [wTryRun], [wLineGrp], [wEndDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
