CREATE TABLE [dbo].[mAgentLineCredit]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalLeftHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wCapi__17AF0EE4] DEFAULT ((0)),
[wFreezeLeftHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wFree__18A3331D] DEFAULT ((0)),
[wIOU] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLine__wIOU__19975756] DEFAULT ((0)),
[wIOUForeign] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUF__1A8B7B8F] DEFAULT ((0)),
[wIOUOperate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUO__1B7F9FC8] DEFAULT ((0)),
[wIOUAll] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUA__1C73C401] DEFAULT ((0)),
[wOverdue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__1D67E83A] DEFAULT ((0)),
[wOverdueForeign] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__1E5C0C73] DEFAULT ((0)),
[wOverdueOperate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__1F5030AC] DEFAULT ((0)),
[wOverdueAll] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wOver__204454E5] DEFAULT ((0)),
[wIOUNotCheckout] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUN__2138791E] DEFAULT ((0)),
[wIOUTempStore] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wIOUT__222C9D57] DEFAULT ((0)),
[wSubAgentCapitalUsed] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentLin__wSubA__2320C190] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentLineCredit] ADD CONSTRAINT [PK__mAgentLi__A23A7F578853420C] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [PRIMARY]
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
