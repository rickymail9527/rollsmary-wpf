CREATE TABLE [dbo].[eKPICommSet]
(
[RowID] [bigint] NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wGroupID] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWinLossType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommRate] [decimal] (18, 6) NOT NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTeamLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsBossCustomer] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eKPICommSet_wIsBossCustomer] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eKPICommSet] ADD CONSTRAINT [PK_eCommSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'IOU/CASH', 'SCHEMA', N'dbo', 'TABLE', N'eKPICommSet', 'COLUMN', N'wCommType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/B/Y = 營運', 'SCHEMA', N'dbo', 'TABLE', N'eKPICommSet', 'COLUMN', N'wType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'W=上,L=下', 'SCHEMA', N'dbo', 'TABLE', N'eKPICommSet', 'COLUMN', N'wWinLossType'
GO
