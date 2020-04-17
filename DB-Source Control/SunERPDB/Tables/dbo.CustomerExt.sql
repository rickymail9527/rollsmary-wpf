CREATE TABLE [dbo].[CustomerExt]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CustomerExt_RowID] DEFAULT ((0)),
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_CustomerExt_CustomerRID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CustomerExt_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[ExtType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerExt_Type] DEFAULT (''),
[ExtValue] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerExt_Value] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CustomerExt_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerExt_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CustomerExt] ADD CONSTRAINT [PK_CustomerExt_1] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [CustomerExt_idx01] ON [dbo].[CustomerExt] ([CustomerRID], [ExtType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
