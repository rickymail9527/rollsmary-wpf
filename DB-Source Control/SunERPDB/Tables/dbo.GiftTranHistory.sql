CREATE TABLE [dbo].[GiftTranHistory]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[GiftStatus] [varchar] (20) NOT NULL,
[Remark] [nvarchar] (max) NOT NULL,
[LogDT] [datetime2] NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[OldGiftStatus] [varchar] (20) NULL
)
GO
ALTER TABLE [dbo].[GiftTranHistory] ADD PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
