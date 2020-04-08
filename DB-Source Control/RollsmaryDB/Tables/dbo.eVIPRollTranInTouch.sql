CREATE TABLE [dbo].[eVIPRollTranInTouch]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wLatitude] [numeric] (11, 6) NOT NULL,
[wLongitude] [numeric] (11, 6) NOT NULL,
[wPublicIP] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eVIPRollTranInTouch_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wRecordDatetime] [datetime2] NOT NULL CONSTRAINT [DF__eVIPRollT__wReco__00FCECCD] DEFAULT (getdate()),
[wIsAPI] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPRollTranInTouch] ADD CONSTRAINT [PK_eVIPRollTranInTouch] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eVIPRollTranInTouch_01] ON [dbo].[eVIPRollTranInTouch] ([wCurDateTime] DESC, [wRollTranNo]) INCLUDE ([wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'NOT_TOUCHED = 未接觸, TOUCHED = 已接觸, DONTDISTURB = 不便打擾, LEFT = 已離場', 'SCHEMA', N'dbo', 'TABLE', N'eVIPRollTranInTouch', 'COLUMN', N'wStatus'
GO
