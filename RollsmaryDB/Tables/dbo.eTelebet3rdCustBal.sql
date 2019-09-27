CREATE TABLE [dbo].[eTelebet3rdCustBal]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRid] [bigint] NOT NULL,
[w3rdUserID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCashBal] [numeric] (18, 4) NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelebet3rdCustBal] ADD CONSTRAINT [PK_eTelebet3rdCustBal] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
