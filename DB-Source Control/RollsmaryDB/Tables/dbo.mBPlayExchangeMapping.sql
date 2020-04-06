CREATE TABLE [dbo].[mBPlayExchangeMapping]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wLocation] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranAcDesc] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranAgentCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecAcDesc] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecAgentCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRole] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFmTo] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSpecialAgentCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWinLossCheck] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpecialParticipantCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mBPlayExchangeMapping_wParticipantAgentCode] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mBPlayExchangeMapping] ADD CONSTRAINT [PK__mBPlayEx__FFEE7451CFF69325] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'C = CASH,I = MARKER, CM = 現金M', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wCapitalType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'F | T', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wFmTo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'macau,korea,philippines', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wLocation'
GO
EXEC sp_addextendedproperty N'MS_Description', N'單雙月', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'AGENT | PARTICIPANT | COMP', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wRole'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Special Agent AA840 - 9000013335', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wSpecialAgentCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CAPITAL | COMMISSION | FREE_COMM', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'W = 客上 L = 客下', 'SCHEMA', N'dbo', 'TABLE', N'mBPlayExchangeMapping', 'COLUMN', N'wWinLossCheck'
GO
