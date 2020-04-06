CREATE TABLE [dbo].[CustomerRelate]
(
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_CustomerRelate_wCustomerRID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_AgentCodeIn] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_Status] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CustomerRelate_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerRelate_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CustomerRelate] ADD CONSTRAINT [PK_CustomerRelate] PRIMARY KEY CLUSTERED  ([CustomerRID], [AgentCodeIn]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [CustomerRelate_idx01] ON [dbo].[CustomerRelate] ([AgentCodeIn], [RecStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'CustomerRelate', 'COLUMN', N'RecStatus'
GO
