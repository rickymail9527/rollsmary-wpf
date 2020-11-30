CREATE TABLE [dbo].[GiftTicket]
(
[RowID] [bigint] NOT NULL,
[Code] [varchar] (10) NOT NULL CONSTRAINT [DF_GiftTicket_Code] DEFAULT (''),
[CategoryCode] [varchar] (20) NOT NULL,
[IssueType] [nvarchar] (50) NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftTicket] ADD CONSTRAINT [PK__GiftTick__FFEE745199E20232] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
