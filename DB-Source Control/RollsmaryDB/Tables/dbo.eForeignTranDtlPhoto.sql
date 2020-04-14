CREATE TABLE [dbo].[eForeignTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wStat__3CCB84FA] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eForeignT__wUpdB__3DBFA933] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wUpdD__3EB3CD6C] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eForeignTranDtlPhoto] ADD CONSTRAINT [PK_eForeignTranDtlPhoto] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
