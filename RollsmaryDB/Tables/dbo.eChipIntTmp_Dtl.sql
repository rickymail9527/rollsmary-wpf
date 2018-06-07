CREATE TABLE [dbo].[eChipIntTmp_Dtl]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wPeriod] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NULL,
[wShift1_Open] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__17C67F82] DEFAULT ((0)),
[wShift1_Close] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__18BAA3BB] DEFAULT ((0)),
[wShift2_Open] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__19AEC7F4] DEFAULT ((0)),
[wShift2_Close] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__1AA2EC2D] DEFAULT ((0)),
[wShift3_Open] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__1B971066] DEFAULT ((0)),
[wShift3_Close] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__1C8B349F] DEFAULT ((0)),
[wShift1_Interest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wShif__1D7F58D8] DEFAULT ((0)),
[wShift2_Interest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wShif__1E737D11] DEFAULT ((0)),
[wShift3_Interest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wShif__1F67A14A] DEFAULT ((0)),
[wShift1_OverDueIOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__205BC583] DEFAULT ((0)),
[wShift2_OverDueIOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__214FE9BC] DEFAULT ((0)),
[wShift3_OverDueIOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wShif__22440DF5] DEFAULT ((0)),
[wShift1_IOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipIntTmp_Dtl_wShift1_IOUAmt] DEFAULT ((0)),
[wShift2_IOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipIntTmp_Dtl_wShift2_IOUAmt] DEFAULT ((0)),
[wShift3_IOUAmt] [numeric] (18, 4) NULL CONSTRAINT [DF_eChipIntTmp_Dtl_wShift3_IOUAmt] DEFAULT ((0)),
[wTotalInterest] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wTota__2338322E] DEFAULT ((0)),
[wTotalInterestOverDueDeduct] [numeric] (18, 8) NULL CONSTRAINT [DF__eChipIntT__wTota__242C5667] DEFAULT ((0)),
[wTotalRealInterest] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipIntT__wTota__5B890EF7] DEFAULT ((0)),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eChipIntTmp_Dtl_wUserLineGrp] DEFAULT ('')
) ON [PRIMARY]
GO
CREATE CLUSTERED INDEX [PI_eChipIntTmp_Dtl01] ON [dbo].[eChipIntTmp_Dtl] ([wPeriod], [wAgentCodeIn], [wDate]) ON [PRIMARY]
GO
