CREATE TABLE [dbo].[FinanceAppsTransferDtlHist]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[AppsTransferHistRid] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [char] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL,
[DisplayStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsTransferDtlHist_Location] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[FinanceAppsTransferDtlHist] ADD CONSTRAINT [PK__AppsTran__FFEE74518D53B18C] PRIMARY KEY CLUSTERED  ([RowID])
GO
