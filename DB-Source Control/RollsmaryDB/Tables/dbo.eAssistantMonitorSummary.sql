CREATE TABLE [dbo].[eAssistantMonitorSummary]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wADAccount] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFunction] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCount] [int] NOT NULL,
[wUpdDT] [datetime2] NOT NULL CONSTRAINT [DF_eAssistantMonitorSummary_wUpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[eAssistantMonitorSummary] ADD CONSTRAINT [PK_eAssistantMonitorSummary] PRIMARY KEY CLUSTERED ([RowID])
GO
