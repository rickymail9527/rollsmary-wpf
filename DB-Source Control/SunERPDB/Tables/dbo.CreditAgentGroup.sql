CREATE TABLE [dbo].[CreditAgentGroup]
(
[RowID] [bigint] NOT NULL DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('A'),
[GroupName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT (''),
[UpdBy] [bigint] NOT NULL DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditAgentGroup] ADD CONSTRAINT [PK_CreditAgentGroup] PRIMARY KEY CLUSTERED ([RowID])
GO
