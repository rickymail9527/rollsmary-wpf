CREATE TABLE [dbo].[eChequeTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eChequeTr__wComp__4F47C5E3] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wCage__503BEA1C] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eChequeTr__wCurD__330B79E8] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wShif__531856C7] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wCoun__540C7B00] DEFAULT (''),
[wTranType] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wTran__55009F39] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wAgen__55F4C372] DEFAULT (''),
[wBankCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wBank__56E8E7AB] DEFAULT (''),
[wChqNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wChqN__57DD0BE4] DEFAULT (''),
[wChqCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wChqC__58D1301D] DEFAULT (''),
[wChqDate] [date] NOT NULL,
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eChequeTr__wAmou__5AB9788F] DEFAULT ((0)),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChequeTr__wRema__5BAD9CC8] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eChequeTr__wUpdD__33FF9E21] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eChequeTran] ADD CONSTRAINT [PK__eChequeTran__4E53A1AA] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
