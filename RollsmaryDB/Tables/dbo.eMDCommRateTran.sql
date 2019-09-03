CREATE TABLE [dbo].[eMDCommRateTran]
(
[RowID] [bigint] NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRID] [bigint] NOT NULL,
[wIOUAmtHKD] [numeric] (22, 4) NOT NULL,
[wOp_IOUAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommRateTran_wOp_IOUAmtHKD] DEFAULT ((0)),
[wSettleIOUAmtHKD] [numeric] (22, 4) NOT NULL,
[wReturnMRate] [numeric] (22, 6) NOT NULL,
[wAgentCount] [int] NOT NULL,
[wActiveCount] [int] NOT NULL,
[wCreditRatioTargetCount] [int] NOT NULL CONSTRAINT [DF_eMDCommRateTran_wCreditRatioTargetCount] DEFAULT ((0)),
[wLoseCount] [int] NOT NULL,
[wActiveRate] [numeric] (12, 6) NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wMissAgentCount] [int] NOT NULL CONSTRAINT [DF_eMDCommRateTran_wMissAgentCount] DEFAULT ((0)),
[wMissAgentRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eMDCommRateTran_wMissAgentRate] DEFAULT ((0)),
[wMissAgentRollHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommRateTran_wMissAgentRollHKD] DEFAULT ((0)),
[wNonMissAgentCount] [int] NOT NULL CONSTRAINT [DF_eMDCommRateTran_wNonMissAgentCount] DEFAULT ((0)),
[wNonMissAgentRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eMDCommRateTran_wNonMissAgentRate] DEFAULT ((0)),
[wNonMissAgentRollHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommRateTran_wNonMissAgentRollHKD] DEFAULT ((0)),
[wPreLost1Count] [int] NOT NULL CONSTRAINT [DF_eMDCommRateTran_wPreLost1Count] DEFAULT ((0)),
[wPreLost2Count] [int] NOT NULL CONSTRAINT [DF_eMDCommRateTran_wPreLost2Count] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eMDCommRateTran] ADD CONSTRAINT [PK_eMDCommRateTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額不達標戶口數', 'SCHEMA', N'dbo', 'TABLE', N'eMDCommRateTran', 'COLUMN', N'wCreditRatioTargetCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'90日或以上流失', 'SCHEMA', N'dbo', 'TABLE', N'eMDCommRateTran', 'COLUMN', N'wLoseCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'30 - 59日流失', 'SCHEMA', N'dbo', 'TABLE', N'eMDCommRateTran', 'COLUMN', N'wPreLost1Count'
GO
EXEC sp_addextendedproperty N'MS_Description', N'60 - 89日流失', 'SCHEMA', N'dbo', 'TABLE', N'eMDCommRateTran', 'COLUMN', N'wPreLost2Count'
GO
