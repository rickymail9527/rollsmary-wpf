CREATE TABLE [dbo].[eTipsTran]
(
[RowID] [bigint] NOT NULL,
[wRegion] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCurrCode_Org] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount_Org] [numeric] (18, 4) NOT NULL,
[wPayMethod] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark_Org] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranDateTime] [datetime2] NULL,
[wTranBy] [bigint] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTipsTran] ADD CONSTRAINT [PK_eTipsTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
