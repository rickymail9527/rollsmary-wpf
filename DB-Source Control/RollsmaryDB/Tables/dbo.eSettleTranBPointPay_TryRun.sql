CREATE TABLE [dbo].[eSettleTranBPointPay_TryRun]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wYear__56C2C32C] DEFAULT (''),
[wFromAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wFrom__57B6E765] DEFAULT (''),
[wToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wToAg__58AB0B9E] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wCurr__599F2FD7] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wAmou__5A935410] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wStat__5B877849] DEFAULT ('O'),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wIsVo__5C7B9C82] DEFAULT ('N'),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wGuid__5D6FC0BB] DEFAULT (''),
[wSettleTranNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wSett__5E63E4F4] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleTranBPointPay_TryRun] ADD CONSTRAINT [PK_eSettleTranBPointPay_TryRun] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
GRANT DELETE ON  [dbo].[eSettleTranBPointPay_TryRun] TO [acssupport]
GO
GRANT INSERT ON  [dbo].[eSettleTranBPointPay_TryRun] TO [acssupport]
GO
GRANT SELECT ON  [dbo].[eSettleTranBPointPay_TryRun] TO [acssupport]
GO
