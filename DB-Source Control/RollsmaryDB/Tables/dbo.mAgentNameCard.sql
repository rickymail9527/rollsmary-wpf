CREATE TABLE [dbo].[mAgentNameCard]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCountry] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompanyName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wComp__59CEDC6A] DEFAULT (''),
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wTitl__5AC300A3] DEFAULT (''),
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wAddr__5BB724DC] DEFAULT (''),
[wPhone] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wPhon__5CAB4915] DEFAULT (''),
[wEmail] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentNam__wEmai__5D9F6D4E] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentNam__wUpdD__5E939187] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentNameCard] ADD CONSTRAINT [PK_mAgentNameCard] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
