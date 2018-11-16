CREATE TABLE [dbo].[eAgentFollowMovement]
(
[RowID] [bigint] NOT NULL,
[wCreateDate] [datetime2] NOT NULL,
[wCreateBy] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wApproveStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExportPDFVersion] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExportPDFDate] [datetime2] NULL,
[wExportPDFBy] [bigint] NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentFollowMovement] ADD CONSTRAINT [PK_eAgentFollowMovement] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
