CREATE TABLE [dbo].[eExpTranSettle]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eExpTranS__wComp__1A69E950] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eExpTranS__wCage__1B5E0D89] DEFAULT (''),
[wExpRID] [bigint] NULL,
[wSettleRID] [bigint] NULL,
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__tmp_ms_xx__wAmou__36A7CBF9] DEFAULT ((0)),
[wType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wType__379BF032] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eExpTranS__wUpdD__4DBF7024] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eExpTranSettle] ADD CONSTRAINT [PK__eExpTranSettle__1975C517] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
