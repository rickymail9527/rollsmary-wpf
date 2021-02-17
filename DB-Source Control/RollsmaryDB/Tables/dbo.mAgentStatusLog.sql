CREATE TABLE [dbo].[mAgentStatusLog]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus_org] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAuthBy] [bigint] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentStatusLog] ADD CONSTRAINT [PK_mAgentStatusLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
