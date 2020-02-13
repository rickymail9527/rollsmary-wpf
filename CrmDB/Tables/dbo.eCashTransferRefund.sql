CREATE TABLE [dbo].[eCashTransferRefund]
(
[RowID] [bigint] NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefRID] [bigint] NULL,
[wInAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOutAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [decimal] (18, 4) NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCashTransferStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTransferGUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [CRM_DATA]
GO
