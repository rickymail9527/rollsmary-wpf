CREATE TABLE [dbo].[eRollTranDtlSection]
(
[RowID] [bigint] NOT NULL,
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSection] [int] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollTranDtlSection] ADD CONSTRAINT [PK_eRollTranDtlSection] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlSection01] ON [dbo].[eRollTranDtlSection] ([wTranNo], [wSection], [wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
