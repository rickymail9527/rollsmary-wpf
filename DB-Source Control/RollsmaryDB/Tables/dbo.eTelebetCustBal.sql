CREATE TABLE [dbo].[eTelebetCustBal]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRid] [bigint] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelebetCustBal] ADD CONSTRAINT [PK_eTelebetCustBal] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
