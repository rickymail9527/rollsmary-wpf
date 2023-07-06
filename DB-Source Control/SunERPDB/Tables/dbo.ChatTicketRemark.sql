CREATE TABLE [dbo].[ChatTicketRemark]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ChatTicketRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Remark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[ChatTicketRemark] ADD CONSTRAINT [PK_ChatTicketRemark] PRIMARY KEY CLUSTERED ([RowID])
GO
