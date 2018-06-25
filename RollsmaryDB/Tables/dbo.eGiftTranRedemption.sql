CREATE TABLE [dbo].[eGiftTranRedemption]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wCurD__23ED2A9C] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEventDtlRid] [bigint] NOT NULL,
[wGiftRid] [bigint] NOT NULL,
[wValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eGiftTran__wValu__24E14ED5] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wUpdD__25D5730E] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eGiftTran__wIsVo__26C99747] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eGiftTranRedemption] ADD CONSTRAINT [eGiftTranRedemption_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
