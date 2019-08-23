CREATE TABLE [dbo].[eAgentAccountTypeTranV2]
(
[RowID] [bigint] NOT NULL,
[wBatchNo] [int] NOT NULL,
[wDate] [date] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountTypeFm] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountTypeTo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wValidDate] [date] NOT NULL,
[wNormalCount] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wNormalCount] DEFAULT ((0)),
[wStarCount] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wStarCount] DEFAULT ((0)),
[wKingCount] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wKingCount] DEFAULT ((0)),
[wRollingAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRollingAmt] DEFAULT ((0)),
[wIsManual] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsManual] DEFAULT ('N'),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRemark] DEFAULT (N''),
[wMemberDate] [datetime2] NULL,
[wLevelDate] [datetime2] NULL,
[wAgentLabelElite] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentAccountTypeTranV2] ADD CONSTRAINT [PK_eAgentAccountTypeTranV2] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [idxNC01_eAgentAccountTypeTranV2_wDate] ON [dbo].[eAgentAccountTypeTranV2] ([wDate], [wAgentCodeIn]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'用於會籍變時有尊華會時才記錄,e.g. 由尊華會-->尊盈會,  或尊盈會-->尊華會時, 記錄當時的類別有什麼.', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wAgentLabelElite'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否手動', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsManual'
GO
EXEC sp_addextendedproperty N'MS_Description', N'E - 延期 / D 降級 / U 升級 / [ - ] 轉層', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wStatus'
GO
