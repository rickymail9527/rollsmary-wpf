CREATE TABLE [dbo].[mCustomerMergerLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTableRowID] [bigint] NULL,
[wCurrentCustomerID] [bigint] NULL,
[wUpdateCustomerID] [bigint] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCustomer__wUpdD__3EE8D796] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustomerMergerLog] ADD CONSTRAINT [mCustomerMergerLog_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
