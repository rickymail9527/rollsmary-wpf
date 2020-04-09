CREATE TABLE [dbo].[eQuestionnaireResult]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wVersion] [int] NOT NULL,
[wQuestion] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOtherValue] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHandledBy] [bigint] NOT NULL,
[wApprovedBy] [bigint] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eQuestionnaireResult] ADD CONSTRAINT [PK_wQuestionnaireResult] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
