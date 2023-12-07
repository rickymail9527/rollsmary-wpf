CREATE TABLE [ipt].[eChipTranDatas]
(
[RowId] [uniqueidentifier] NULL CONSTRAINT [DF_eChipTranDatas_RowId] DEFAULT (newid()),
[wMainCompNo] [int] NULL,
[wMainCageCodeIn] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMainCounter] [int] NULL,
[wCompNo] [int] NULL,
[wCageCodeIn] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCounter] [int] NULL,
[wUpdBy] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDepositor] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFuncCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSearchOverSea] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 0) NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFromStoreType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToStoreType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (10, 6) NULL,
[wFxRateToHKD] [numeric] (10, 6) NULL,
[IsIgnore] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IsProc] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eChipTranDatas_InProc] DEFAULT ('N'),
[ErrCode] [int] NULL,
[ErrMsg] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
