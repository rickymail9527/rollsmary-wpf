CREATE TABLE [dbo].[FinanceAppsTransferHist]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[TransferDt] [datetime2] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [char] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Location] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsTransferHist_Location] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[FinanceAppsTransferHist] ADD CONSTRAINT [PK__AppsTran__FFEE74517CD2C9DC] PRIMARY KEY CLUSTERED  ([RowID])
GO
