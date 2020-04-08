CREATE TABLE [dbo].[OrderItem]
(
[RowID] [bigint] NOT NULL,
[ItemCategoryRID] [bigint] NOT NULL,
[SubCategoryCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SubCategoryEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amt] [numeric] (18, 4) NOT NULL,
[ServiceCharge] [int] NOT NULL,
[ItemChoiceRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_OrderItem_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_OrderItem_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[OrderItem] ADD CONSTRAINT [PK_OrderItem] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'OrderItem', 'COLUMN', N'RecStatus'
GO
