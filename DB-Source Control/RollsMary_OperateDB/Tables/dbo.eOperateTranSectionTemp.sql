CREATE TABLE [dbo].[eOperateTranSectionTemp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranDtlRID] [bigint] NOT NULL,
[wCompNo] [int] NULL,
[wXMLOperateTranCompLst] [xml] NULL,
[wCurrentSectionNo] [int] NULL,
[wCurrentSectionRolling] [numeric] (18, 4) NULL,
[wCurrentSectionWinLoss] [numeric] (18, 4) NULL,
[wNextCapitalTemp] [numeric] (18, 4) NULL,
[wNextCapitalTempRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNextOnTableCapitalAmt] [numeric] (18, 4) NULL,
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDefaultMainCompNo] [int] NULL,
[wSettleShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wCurrentSectionRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNextRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroduceRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatusPlace] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NULL,
[wOperateTranCompChgLst] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOpenAmountStr] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eOperateTranSectionTemp] ADD CONSTRAINT [PK_eOperateTranSectionTemp] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
