CREATE TABLE [dbo].[mNameCard]
(
[RowID] [bigint] NOT NULL,
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wCountry] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompanyName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentNameCard_wCompanyName] DEFAULT (''),
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentNameCard_wTitle] DEFAULT (''),
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentNameCard_wAddress] DEFAULT (''),
[wPhone] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentNameCard_wPhone] DEFAULT (''),
[wEmail] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentNameCard_wEmail] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mNameCard_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentNameCard_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mNameCard] ADD CONSTRAINT [PK_mNameCard] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM要求, BD部門需要存儲戶口的名片, 不同地區的 Title 係咩', 'SCHEMA', N'dbo', 'TABLE', N'mNameCard', NULL, NULL
GO
