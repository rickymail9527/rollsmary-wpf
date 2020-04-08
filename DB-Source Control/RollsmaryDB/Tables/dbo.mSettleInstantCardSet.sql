CREATE TABLE [dbo].[mSettleInstantCardSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wCageCodeIn] DEFAULT (''),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wType] DEFAULT (''),
[wLevel] [int] NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wLevel] DEFAULT ((0)),
[wInstantCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wInstantCodeIn] DEFAULT (''),
[wDesc] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wDesc] DEFAULT (''),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wLineGrp] DEFAULT (''),
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wLvlAgentCodeIn] DEFAULT (''),
[wCustomerRID] [bigint] NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wCustomerRID] DEFAULT ((0)),
[wValue] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wValue] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wStatus] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_mSettleInstantCardSet_wUpdBy] DEFAULT ((1000000000)),
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSettleInstantCardSet] ADD CONSTRAINT [PK_mSettleInstantCardSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mSettleInstantCardSet_01] ON [dbo].[mSettleInstantCardSet] ([wLevel], [wType], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'存卡時的客人名稱', 'SCHEMA', N'dbo', 'TABLE', N'mSettleInstantCardSet', 'COLUMN', N'wCustomerRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'即出卡的戶口 - wAgentCodeIn', 'SCHEMA', N'dbo', 'TABLE', N'mSettleInstantCardSet', 'COLUMN', N'wInstantCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'這戶口的下線要使用的即出卡設定', 'SCHEMA', N'dbo', 'TABLE', N'mSettleInstantCardSet', 'COLUMN', N'wLvlAgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'其他設定用', 'SCHEMA', N'dbo', 'TABLE', N'mSettleInstantCardSet', 'COLUMN', N'wValue'
GO
