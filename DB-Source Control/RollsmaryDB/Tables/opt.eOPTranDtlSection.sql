CREATE TABLE [opt].[eOPTranDtlSection]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wSectionNo] [int] NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIntroducer] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMutiplyPercentage] [numeric] (18, 4) NOT NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusPlace] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusOperate] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL,
[wCapitalFxRateDiv] [numeric] (12, 6) NULL,
[wCustAmount] [numeric] (18, 4) NULL,
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustFxRate] [numeric] (12, 6) NOT NULL,
[wCustFxRateDiv] [numeric] (12, 6) NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wRolling] [numeric] (18, 4) NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL,
[wImportRid] [bigint] NOT NULL,
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleAmount] [numeric] (18, 4) NULL,
[wGameSite] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOPTranDtlSection_wGameSite] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [opt].[eOPTranDtlSection] ADD CONSTRAINT [PK_opt.eOPTranDtlSection] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'From RollsMary_Operate.dbo.eOperateTranDtl.wGameSite, 用wImportRid(eOperateTranDtlSection.RowID)關聯 OP#35207', 'SCHEMA', N'opt', 'TABLE', N'eOPTranDtlSection', 'COLUMN', N'wGameSite'
GO
