CREATE TABLE [dbo].[eBPlayTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__3EFDE62F] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdB__3FF20A68] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__40E62EA1] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBPlayTranDtlPhoto] ADD CONSTRAINT [PK_eBPlayTranDtlPhoto] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
