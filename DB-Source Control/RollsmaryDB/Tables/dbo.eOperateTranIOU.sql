CREATE TABLE [dbo].[eOperateTranIOU]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranDtlRID] [bigint] NOT NULL,
[wSPIOURID] [bigint] NULL,
[wSPIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIOURID] [bigint] NOT NULL,
[wIOUType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eOperateT__wUpdD__68DF1162] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eOperateTranIOU] ADD CONSTRAINT [eOperateTranIOU_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
