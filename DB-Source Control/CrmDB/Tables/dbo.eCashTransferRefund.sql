CREATE TABLE [dbo].[eCashTransferRefund]
(
[RowID] [bigint] NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wInAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOutAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [decimal] (18, 4) NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTransferGUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCounterRid] [bigint] NOT NULL CONSTRAINT [DF_eCashTransferRefund_wCounterRid] DEFAULT ((0)),
[wCancelReason] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransferRefund_wCancelReason] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[eCashTransferRefund] ADD CONSTRAINT [PK_eCashTransferRefund] PRIMARY KEY CLUSTERED ([RowID])
GO
