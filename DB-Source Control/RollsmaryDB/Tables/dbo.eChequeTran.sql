CREATE TABLE [dbo].[eChequeTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eChequeTr__wComp__507D77EC] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wCage__51719C25] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eChequeTr__wCurD__5265C05E] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wShif__5359E497] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wCoun__544E08D0] DEFAULT (''),
[wTranType] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wTran__55422D09] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wAgen__56365142] DEFAULT (''),
[wBankCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wBank__572A757B] DEFAULT (''),
[wChqNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wChqN__581E99B4] DEFAULT (''),
[wChqCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wChqC__5912BDED] DEFAULT (''),
[wChqDate] [date] NOT NULL,
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eChequeTr__wAmou__5A06E226] DEFAULT ((0)),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wRema__5AFB065F] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eChequeTr__wUpdD__5BEF2A98] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eChequeTran] ADD CONSTRAINT [PK__eChequeTran__4E53A1AA] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
