CREATE TABLE [dbo].[eAppsRegistrationInfo]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAppsID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegistrationID] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAppsRegi__wStat__7080332A] DEFAULT ('A')
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eAppsRegistrationInfo] ADD CONSTRAINT [PK_eAppsRegistrationInfo] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
