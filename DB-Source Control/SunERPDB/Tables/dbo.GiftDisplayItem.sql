CREATE TABLE [dbo].[GiftDisplayItem]
(
[RowID] [bigint] NOT NULL,
[AccountType] [varchar] (10) NOT NULL,
[CategoryCode] [varchar] (50) NULL,
[SeqNo] [int] NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[CrtBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftDisplayItem] ADD CONSTRAINT [PK_GiftDisplayItem] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
