CREATE TABLE [dbo].[eOperateTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wStat__790C22E1] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eOperateT__wUpdB__76D69450] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wUpdD__74D93D45] DEFAULT ([dbo].[fnUTC8Now]()),
[wImportRID] [bigint] NULL,
[wGameSet] [int] NULL CONSTRAINT [DF__eOperateT__wGame__77CAB889] DEFAULT ((1)),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wTabl__78BEDCC2] DEFAULT ('')
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eOperateTranDtlPhoto] ADD CONSTRAINT [eOperateTranDtlPhoto_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
