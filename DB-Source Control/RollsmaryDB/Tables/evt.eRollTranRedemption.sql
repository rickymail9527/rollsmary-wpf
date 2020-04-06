CREATE TABLE [evt].[eRollTranRedemption]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eRollTranRedemption_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wDate] [date] NOT NULL,
[wRollTranRID] [bigint] NOT NULL,
[wRollingKey] [numeric] (22, 4) NOT NULL,
[wRolling] [numeric] (22, 4) NOT NULL,
[wRollingRatio] [numeric] (12, 4) NOT NULL,
[wIsOverdueHoldComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranRedemption_wIsOverdueHoldComm] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eRollTranRedemption_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsOverdue] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranRedemption_wIsOverdue] DEFAULT ('N'),
[wIsPenalty] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranRedemption_wIsPenalty] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [evt].[eRollTranRedemption] ADD CONSTRAINT [evt.eRollTranRedemption] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'check hold comm IOU overdue or not', 'SCHEMA', N'evt', 'TABLE', N'eRollTranRedemption', 'COLUMN', N'wIsOverdueHoldComm'
GO
