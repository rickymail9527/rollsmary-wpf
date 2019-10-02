CREATE TABLE [dbo].[eRollTranDtlIOU]
(
[RowID] [bigint] NOT NULL,
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReferRID] [bigint] NOT NULL,
[wIOURefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollTranDtlIOU] ADD CONSTRAINT [PK_eRollTranDtlIOU] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlIOU_02] ON [dbo].[eRollTranDtlIOU] ([wIOURefNo]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlIOU_01] ON [dbo].[eRollTranDtlIOU] ([wReferRID], [wTranNo], [wIOURefNo]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlIOU01] ON [dbo].[eRollTranDtlIOU] ([wTranNo]) ON [OLTP_IFG]
GO
