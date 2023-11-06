CREATE TABLE [dbo].[eGiftTranRedemption]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wCurD__5FCC3F22] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEventDtlRid] [bigint] NOT NULL,
[wGiftRid] [bigint] NOT NULL,
[wValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eGiftTran__wValu__60C0635B] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eGiftTran__wUpdD__61B48794] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eGiftTran__wIsVo__62A8ABCD] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eGiftTranRedemption] ADD CONSTRAINT [eGiftTranRedemption_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
