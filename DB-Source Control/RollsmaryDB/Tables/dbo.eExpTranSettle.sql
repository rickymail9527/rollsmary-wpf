CREATE TABLE [dbo].[eExpTranSettle]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eExpTranS__wComp__6326380C] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eExpTranS__wCage__641A5C45] DEFAULT (''),
[wExpRID] [bigint] NULL,
[wSettleRID] [bigint] NULL,
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eExpTranS__wAmou__650E807E] DEFAULT ((0)),
[wType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTranS__wType__6602A4B7] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eExpTranS__wUpdD__66F6C8F0] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eExpTranSettle] ADD CONSTRAINT [PK__eExpTranSettle__1975C517] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
