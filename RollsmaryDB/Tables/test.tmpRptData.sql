CREATE TABLE [test].[tmpRptData]
(
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompNo] [int] NULL,
[wName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NULL,
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 6) NULL
) ON [OLTP_DFG]
GO
