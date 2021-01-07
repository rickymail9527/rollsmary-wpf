CREATE TABLE [dbo].[eTelebet3rdTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wCustomerRid] [bigint] NOT NULL,
[wCurrCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NULL,
[wSessionID] [bigint] NULL,
[wTranNo] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelebet3rdTran] ADD CONSTRAINT [PK_eTelebet3rdTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
