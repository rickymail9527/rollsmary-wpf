CREATE TABLE [dbo].[mAgentPreference]
(
[RowID] [bigint] NOT NULL,
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentPreference_wRefTable] DEFAULT (''),
[wRefRid] [bigint] NOT NULL CONSTRAINT [DF_mAgentPreference_wRefRid] DEFAULT ((0)),
[wPreferenceCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentPreference_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentPreference] ADD CONSTRAINT [PK_mAgentPreference] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
