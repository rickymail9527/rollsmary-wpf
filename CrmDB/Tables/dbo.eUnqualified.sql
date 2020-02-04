CREATE TABLE [dbo].[eUnqualified]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wUnqualifiedType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUnqualifiedStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReason] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDetails] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFollowUpDetails] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCounterRid] [bigint] NOT NULL CONSTRAINT [DF_eUnqualified_wCounterRid_1] DEFAULT ((0)),
[wBookingRid] [bigint] NOT NULL CONSTRAINT [DF_eUnqualified_wBookingRid] DEFAULT ((-1)),
[wBookingType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUnqualif__wBook__6A5D4580] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eUnqualified] ADD CONSTRAINT [PK_eUnqualified] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'相關的預訂記錄', 'SCHEMA', N'dbo', 'TABLE', N'eUnqualified', 'COLUMN', N'wBookingRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'預訂類型', 'SCHEMA', N'dbo', 'TABLE', N'eUnqualified', 'COLUMN', N'wBookingType'
GO
