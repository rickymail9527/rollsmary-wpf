CREATE TABLE [dbo].[CustomerRelate]
(
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_CustomerRelate_wCustomerRID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_AgentCodeIn] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_Status] DEFAULT (''),
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_RecType] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CustomerRelate_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerRelate_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CustomerRelate] ADD CONSTRAINT [PK_CustomerRelate] PRIMARY KEY CLUSTERED  ([CustomerRID], [AgentCodeIn])
GO
CREATE NONCLUSTERED INDEX [CustomerRelate_idx01] ON [dbo].[CustomerRelate] ([AgentCodeIn], [RecStatus])
GO
