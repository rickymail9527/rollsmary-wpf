CREATE TABLE [dbo].[eCompWinLossTranRatio]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRatio] [numeric] (18, 2) NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCompWinLossTranRatio_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eCompWinLossTranRatio_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCompWinLossTranRatio] ADD CONSTRAINT [PK_eCompWinLossTranRatio] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'LOCATIONGRP|COMP', 'SCHEMA', N'dbo', 'TABLE', N'eCompWinLossTranRatio', 'COLUMN', N'wType'
GO
