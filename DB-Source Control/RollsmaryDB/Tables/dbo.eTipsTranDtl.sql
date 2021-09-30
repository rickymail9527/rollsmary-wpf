CREATE TABLE [dbo].[eTipsTranDtl]
(
[RowID] [bigint] NOT NULL,
[wTipsTranRowID] [bigint] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUsrRID] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTipsTranDtl] ADD CONSTRAINT [PK_eTipsTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
