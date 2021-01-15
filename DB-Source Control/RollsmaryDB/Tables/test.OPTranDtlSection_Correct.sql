CREATE TABLE [test].[OPTranDtlSection_Correct]
(
[wImportRid] [bigint] NOT NULL,
[wOPTranDtlSectionRid] [bigint] NOT NULL,
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 4) NULL
) ON [OLTP_DFG]
GO
