CREATE TABLE [dbo].[eCreditControlAssess]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] (0) NOT NULL CONSTRAINT [DF__eCreditCo__wCurD__2AECCBE1] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wDept] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] (0) NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__2BE0F01A] DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditControlAssess_wStatus] DEFAULT ('A'),
[wAssessors] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditControlAssess] ADD CONSTRAINT [PK__eCreditC__FFEE7451B148D9FE] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlAssess_01] ON [dbo].[eCreditControlAssess] ([wAgentCodeIn]) INCLUDE ([RowID], [wRemark]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlAssess02] ON [dbo].[eCreditControlAssess] ([wDate]) INCLUDE ([RowID], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlAssess01] ON [dbo].[eCreditControlAssess] ([wDept], [wStatus]) INCLUDE ([wAgentCodeIn], [wDate], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Dept', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlAssess', 'COLUMN', N'wDept'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Ref by CC Case', 'SCHEMA', N'dbo', 'TABLE', N'eCreditControlAssess', 'COLUMN', N'wRefNo'
GO
