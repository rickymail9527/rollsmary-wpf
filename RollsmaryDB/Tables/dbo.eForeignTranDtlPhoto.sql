CREATE TABLE [dbo].[eForeignTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wStat__60407517] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eForeignT__wUpdB__733B0D96] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wUpdD__5EE9FC26] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eForeignTranDtlPhoto] ADD CONSTRAINT [PK_eForeignTranDtlPhoto] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
