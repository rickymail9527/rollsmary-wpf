CREATE TABLE [dbo].[eOperateTranTrip]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eOperateTranTrip_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wTripGroupNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranTrip_wTripGroupNo] DEFAULT (''),
[wOperateRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranTrip_wOperateRefNo] DEFAULT (''),
[wSysRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranTrip_wSysRemark] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranTrip_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL CONSTRAINT [DF_eOperateTranTrip_wCrtBy] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eOperateTranTrip_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eOperateTranTrip_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[eOperateTranTrip] ADD CONSTRAINT [PK_eOperateTranTrip] PRIMARY KEY CLUSTERED  ([RowID])
GO
EXEC sp_addextendedproperty N'MS_Description', N'OP#38809 關聯營運單（用來串連同一個客人在同一個trip ）', 'SCHEMA', N'dbo', 'TABLE', N'eOperateTranTrip', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'關聯單號', 'SCHEMA', N'dbo', 'TABLE', N'eOperateTranTrip', 'COLUMN', N'wOperateRefNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T  A關聯， T取消關聯', 'SCHEMA', N'dbo', 'TABLE', N'eOperateTranTrip', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'系統備註, 關聯的單號', 'SCHEMA', N'dbo', 'TABLE', N'eOperateTranTrip', 'COLUMN', N'wSysRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'GroupNo ， 每次加1', 'SCHEMA', N'dbo', 'TABLE', N'eOperateTranTrip', 'COLUMN', N'wTripGroupNo'
GO
