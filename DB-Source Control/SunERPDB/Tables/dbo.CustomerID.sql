CREATE TABLE [dbo].[CustomerID]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CustomerID_RowID] DEFAULT ((0)),
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_CustomerID_CustomerRID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CustomerID_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[IDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerID_IDType] DEFAULT (''),
[IDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerID_IDNo] DEFAULT (''),
[IDNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerID_IDNationality] DEFAULT (''),
[IDName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerID_Name] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerID_Status] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CustomerID_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerID_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CustomerID] ADD CONSTRAINT [PK_CustomerID] PRIMARY KEY CLUSTERED  ([RowID], [CustomerRID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [CustomerID_idx01] ON [dbo].[CustomerID] ([CustomerRID], [CrtTimestamp], [RecStatus]) INCLUDE ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'CustomerID', 'COLUMN', N'RecStatus'
GO
