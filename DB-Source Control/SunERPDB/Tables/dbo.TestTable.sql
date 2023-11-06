CREATE TABLE [dbo].[TestTable]
(
[RowID] [bigint] NOT NULL,
[ColumnOne] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DialCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PhoneNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL
)
GO
CREATE UNIQUE CLUSTERED INDEX [IX_TestTable] ON [dbo].[TestTable] ([DialCode], [PhoneNo])
GO
