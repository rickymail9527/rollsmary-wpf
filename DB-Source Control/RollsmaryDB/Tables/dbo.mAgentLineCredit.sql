CREATE TABLE [dbo].[mAgentLineCredit]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalLeftHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wCapi__0CB25D84] DEFAULT ((0)),
[wFreezeLeftHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wFree__0DA681BD] DEFAULT ((0)),
[wIOU] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLine__wIOU__0E9AA5F6] DEFAULT ((0)),
[wIOUForeign] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUF__0F8ECA2F] DEFAULT ((0)),
[wIOUOperate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUO__1082EE68] DEFAULT ((0)),
[wIOUAll] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUA__117712A1] DEFAULT ((0)),
[wOverdue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__126B36DA] DEFAULT ((0)),
[wOverdueForeign] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__135F5B13] DEFAULT ((0)),
[wOverdueOperate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__14537F4C] DEFAULT ((0)),
[wOverdueAll] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__1547A385] DEFAULT ((0)),
[wIOUNotCheckout] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUN__163BC7BE] DEFAULT ((0)),
[wIOUTempStore] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUT__172FEBF7] DEFAULT ((0)),
[wSubAgentCapitalUsed] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wSubA__18241030] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentLineCredit] ADD CONSTRAINT [PK__mAgentLi__A23A7F57D9C12C7F] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'M', 'SCHEMA', N'dbo', 'TABLE', N'mAgentLineCredit', 'COLUMN', N'wIOU'
GO
EXEC sp_addextendedproperty N'MS_Description', N'M + 海外 + 營運', 'SCHEMA', N'dbo', 'TABLE', N'mAgentLineCredit', 'COLUMN', N'wIOUAll'
GO
EXEC sp_addextendedproperty N'MS_Description', N'M + 海外', 'SCHEMA', N'dbo', 'TABLE', N'mAgentLineCredit', 'COLUMN', N'wIOUForeign'
GO
EXEC sp_addextendedproperty N'MS_Description', N'M + 營運', 'SCHEMA', N'dbo', 'TABLE', N'mAgentLineCredit', 'COLUMN', N'wIOUOperate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'扣減下線股本/月息', 'SCHEMA', N'dbo', 'TABLE', N'mAgentLineCredit', 'COLUMN', N'wSubAgentCapitalUsed'
GO
