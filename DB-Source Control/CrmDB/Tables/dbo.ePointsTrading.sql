CREATE TABLE [dbo].[ePointsTrading]
(
[RowID] [bigint] NOT NULL,
[wRequestDt] [datetime2] NOT NULL,
[wTargetExpiryDate] [date] NOT NULL,
[wTargetAmt] [numeric] (18, 4) NOT NULL,
[wTargetDiscountRatio] [numeric] (18, 4) NOT NULL,
[wAmtDone] [numeric] (18, 4) NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPointsType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTradingType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTradingStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wOutstandAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__ePointsTr__wOuts__79F48ECB] DEFAULT ((0.0000)),
[wFollowStaffRid] [bigint] NOT NULL CONSTRAINT [DF__ePointsTr__wFoll__7CD0FB76] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[ePointsTrading] ADD CONSTRAINT [PK_ePointsTradingTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'', 'SCHEMA', N'dbo', 'TABLE', N'ePointsTrading', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'跟單員工', 'SCHEMA', N'dbo', 'TABLE', N'ePointsTrading', 'COLUMN', N'wFollowStaffRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'餘額', 'SCHEMA', N'dbo', 'TABLE', N'ePointsTrading', 'COLUMN', N'wOutstandAmt'
GO
