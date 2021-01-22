CREATE TABLE [dbo].[eLimoOrderDtl]
(
[RowID] [bigint] NOT NULL,
[wLimoOrderRid] [bigint] NOT NULL,
[wOrderID] [bigint] NOT NULL,
[wCheckpointTitle] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wArrivedSeqNo] [int] NOT NULL,
[wCreateDateTime] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eLimoOrderDtl] ADD CONSTRAINT [PK_eLimoOrderDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eLimoOrderDtl01] ON [dbo].[eLimoOrderDtl] ([wLimoOrderRid]) INCLUDE ([wArrivedSeqNo], [wCheckpointTitle], [wCreateDateTime], [wOrderID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
