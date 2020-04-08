CREATE TABLE [dbo].[eHotelRequestDtl]
(
[RowID] [bigint] NOT NULL,
[wHotelRequestRid] [bigint] NOT NULL,
[wHotelCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLine] [int] NOT NULL,
[wCounterRid] [bigint] NOT NULL,
[wTotalProvideRoomQty] [int] NOT NULL,
[wIsReject] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eHotelRequestDtl_wSeqNo] DEFAULT ((0)),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCrtByCounterRid] [bigint] NOT NULL,
[wPriority] [int] NOT NULL CONSTRAINT [DF_eHotelRequestDtl_wPriority] DEFAULT ((0)),
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelRequestDtl_wRemark] DEFAULT (N''),
[wHotelRid] [bigint] NOT NULL CONSTRAINT [DF__eHotelReq__wHote__7E1A256A] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eHotelRequestDtl] ADD CONSTRAINT [PK_eHotelRequestDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'不派房時, 需要輸入原因', 'SCHEMA', N'dbo', 'TABLE', N'eHotelRequestDtl', 'COLUMN', N'wRemark'
GO
