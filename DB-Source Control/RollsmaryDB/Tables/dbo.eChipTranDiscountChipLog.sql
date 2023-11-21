CREATE TABLE [dbo].[eChipTranDiscountChipLog]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDepositor] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eChipTranDiscountChipLog__wAmount] DEFAULT ((0)),
[wDiffAmount] [numeric] (18, 4) NOT NULL,
[wDiscountAmount] [numeric] (18, 4) NOT NULL,
[wSourceType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode_Org] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wCompNo_Org] [int] NULL,
[wCageCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipTranDiscountChipLog_wAmount_Org] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[eChipTranDiscountChipLog] ADD CONSTRAINT [PK_eChipTranDiscountChipLog] PRIMARY KEY CLUSTERED ([RowID])
GO
