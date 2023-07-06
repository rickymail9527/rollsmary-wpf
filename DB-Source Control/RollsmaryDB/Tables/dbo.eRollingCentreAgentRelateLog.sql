CREATE TABLE [dbo].[eRollingCentreAgentRelateLog]
(
[RowID] [bigint] NOT NULL IDENTITY(0, 1),
[wBatchGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wAuthBy] [bigint] NOT NULL,
[wLogData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[eRollingCentreAgentRelateLog] ADD CONSTRAINT [PK_eRollingCentreAgentRelateLog] PRIMARY KEY CLUSTERED ([RowID])
GO
