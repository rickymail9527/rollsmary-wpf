CREATE TABLE [dbo].[CreditFollowSnapshot]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RecDate] [date] NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_RecDate] DEFAULT (''),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_AgentCodeIn] DEFAULT (''),
[CreditTeamRID] [bigint] NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_CreditTeamRID] DEFAULT ((0)),
[CreditFollowRID] [bigint] NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_CreditFollowRID] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_RecStatus] DEFAULT (' '),
[IsSolutionFail] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_IsSolutionFail] DEFAULT ('N'),
[RecType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_RecType] DEFAULT (' '),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_CurrCode] DEFAULT (''),
[TranType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_TranType] DEFAULT (' '),
[ReturnType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_ReturnType] DEFAULT (''),
[Amt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_Amt] DEFAULT ((0)),
[OverdueAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_OverdueAmt] DEFAULT ((0)),
[FreezeAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_FreezeAmt] DEFAULT ((0)),
[PenaltyRtnAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_PenaltyRtnAmt] DEFAULT ((0)),
[AmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_AmtHKD] DEFAULT ((0)),
[OverdueAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_OverdueAmtHKD] DEFAULT ((0)),
[FreezeAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_FreezeAmtHKD] DEFAULT ((0)),
[PenaltyRtnAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_PenaltyRtnAmtHKD] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[DataType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditFollowSnapshot_DataType] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditFollowSnapshot] ADD CONSTRAINT [PK_CreditFollowSnapshot] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'信貸跟進人', 'SCHEMA', N'dbo', 'TABLE', N'CreditFollowSnapshot', 'COLUMN', N'CreditFollowRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LIVE / DATE', 'SCHEMA', N'dbo', 'TABLE', N'CreditFollowSnapshot', 'COLUMN', N'DataType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'F: 已跟進
W: 待審批
N: 未跟進', 'SCHEMA', N'dbo', 'TABLE', N'CreditFollowSnapshot', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'M: IOU
F: 海外
Y: 營運', 'SCHEMA', N'dbo', 'TABLE', N'CreditFollowSnapshot', 'COLUMN', N'RecType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'O - 借
R - 還', 'SCHEMA', N'dbo', 'TABLE', N'CreditFollowSnapshot', 'COLUMN', N'TranType'
GO
