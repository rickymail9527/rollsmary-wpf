CREATE TABLE [dbo].[eTranLogDetail]
(
[RowID] [bigint] NOT NULL,
[wType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wObjectName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAction] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOldValue] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNewValue] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranLogRowID] [bigint] NULL,
[wCurDateTime] [datetime2] NULL,
[wUpdDT] [datetime2] NULL
)
GO
ALTER TABLE [dbo].[eTranLogDetail] ADD PRIMARY KEY CLUSTERED ([RowID])
GO
ALTER TABLE [dbo].[eTranLogDetail] ADD FOREIGN KEY ([wTranLogRowID]) REFERENCES [dbo].[eTranLog] ([RowID])
GO
