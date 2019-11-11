CREATE TABLE [dbo].[eTargetRolling]
(
[RowID] [bigint] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTargetRolling_wCageCodeIn] DEFAULT (''),
[wTargetAmt] [decimal] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTargetRolling_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eTargetRolling_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eTargetRolling_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eTargetRolling] ADD CONSTRAINT [PK_eTargetRolling] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'會計總表 - 每月目標轉碼數 RowID', 'SCHEMA', N'dbo', 'TABLE', N'eTargetRolling', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會計總表 - 每月目標轉碼數 wCompNo', 'SCHEMA', N'dbo', 'TABLE', N'eTargetRolling', 'COLUMN', N'wCompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會計總表 - 每月目標轉碼數 wStatus (''A''/''T'') default ''A''', 'SCHEMA', N'dbo', 'TABLE', N'eTargetRolling', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會計總表 - 每月目標轉碼數 wTargetAmt', 'SCHEMA', N'dbo', 'TABLE', N'eTargetRolling', 'COLUMN', N'wTargetAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會計總表 - 每月目標轉碼數  wUpdBy', 'SCHEMA', N'dbo', 'TABLE', N'eTargetRolling', 'COLUMN', N'wUpdBy'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會計總表 - 每月目標轉碼數 wUpdDt', 'SCHEMA', N'dbo', 'TABLE', N'eTargetRolling', 'COLUMN', N'wUpdDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會計總表 - 每月目標轉碼數 wYearMth', 'SCHEMA', N'dbo', 'TABLE', N'eTargetRolling', 'COLUMN', N'wYearMth'
GO
