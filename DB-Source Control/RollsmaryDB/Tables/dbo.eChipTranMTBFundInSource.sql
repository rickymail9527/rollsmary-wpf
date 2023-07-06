CREATE TABLE [dbo].[eChipTranMTBFundInSource]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBatchGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eChipTranMTBFundInSource_wMTBGameType] DEFAULT (''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eChipTranMTBFundInSource_wRatio] DEFAULT ((0)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eChipTranMTB__wAmount] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eChipTranMTB__wTotSetAmt] DEFAULT ((0)),
[wSourceType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode_Org] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wCompNo_Org] [int] NULL,
[wCageCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipTranMTB_wAmount_Org] DEFAULT ((0)),
[wSettleRid] [bigint] NULL,
[wTotSetAmt_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipTranMTB_wTotSetAmt_Org] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[eChipTranMTBFundInSource] ADD CONSTRAINT [PK_eChipTranMTB] PRIMARY KEY CLUSTERED ([RowID])
GO
