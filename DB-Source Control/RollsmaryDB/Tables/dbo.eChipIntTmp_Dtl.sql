CREATE TABLE [dbo].[eChipIntTmp_Dtl]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wPeriod] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wShift1_Open] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__06D9889D] DEFAULT ((0)),
[wShift1_Close] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__07CDACD6] DEFAULT ((0)),
[wShift2_Open] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__08C1D10F] DEFAULT ((0)),
[wShift2_Close] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__09B5F548] DEFAULT ((0)),
[wShift3_Open] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__0AAA1981] DEFAULT ((0)),
[wShift3_Close] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__0B9E3DBA] DEFAULT ((0)),
[wShift1_Interest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wShif__0C9261F3] DEFAULT ((0)),
[wShift2_Interest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wShif__0D86862C] DEFAULT ((0)),
[wShift3_Interest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wShif__0E7AAA65] DEFAULT ((0)),
[wShift1_OverDueIOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__0F6ECE9E] DEFAULT ((0)),
[wShift2_OverDueIOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__1062F2D7] DEFAULT ((0)),
[wShift3_OverDueIOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__11571710] DEFAULT ((0)),
[wShift1_IOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__124B3B49] DEFAULT ((0)),
[wShift2_IOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__133F5F82] DEFAULT ((0)),
[wShift3_IOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__143383BB] DEFAULT ((0)),
[wTotalInterest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wTota__1527A7F4] DEFAULT ((0)),
[wTotalInterestOverDueDeduct] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wTota__161BCC2D] DEFAULT ((0)),
[wTotalRealInterest] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipIntTmp_Dtl_wTotalRealInterest] DEFAULT ((0)),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eChipIntTmp_Dtl_wUserLineGrp] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eChipIntTmp_Dtl] ADD CONSTRAINT [PK_eChipIntTmp_Dtl] PRIMARY KEY NONCLUSTERED  ([wPeriod], [wAgentCodeIn], [wDate], [wLocationGrp], [wCurrCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
