CREATE TABLE [dbo].[mAgentContract]
(
[RowID] [bigint] NOT NULL,
[wDocumentRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContractType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccompaniedBy] [bigint] NOT NULL CONSTRAINT [DF_mAgentContract_wAccompaniedBy] DEFAULT ((0)),
[wCompleteDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentContract_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentContract] ADD CONSTRAINT [PK_mAgentContract] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
