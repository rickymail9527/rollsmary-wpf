CREATE TABLE [dbo].[eBFTran_DataImport]
(
[RowGuid] [uniqueidentifier] NULL CONSTRAINT [DF_eBFTran_DataImport_RowGuid] DEFAULT (newid()),
[TranDate] [datetime2] NULL,
[wAgentCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[BFAmount] [numeric] (18, 2) NULL,
[Remark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ProcStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eBFTran_DataImport_ProcStatus] DEFAULT ('N'),
[ErrMsg] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ErroCode] [int] NULL
)
GO
