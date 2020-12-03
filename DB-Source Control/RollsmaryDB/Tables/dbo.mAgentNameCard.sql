CREATE TABLE [dbo].[mAgentNameCard]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCountry] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompanyName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wComp__057DB215] DEFAULT (''),
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wTitl__0671D64E] DEFAULT (''),
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wAddr__0765FA87] DEFAULT (''),
[wPhone] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wPhon__085A1EC0] DEFAULT (''),
[wEmail] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wEmai__094E42F9] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentNam__wUpdD__0A426732] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentNameCard] ADD CONSTRAINT [PK_mAgentNameCard] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
