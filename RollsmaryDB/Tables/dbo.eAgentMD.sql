CREATE TABLE [dbo].[eAgentMD]
(
[RowID] [bigint] NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wTeamRid] [bigint] NOT NULL,
[wFollowBy] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wAuthBy] [bigint] NOT NULL,
[wAuthDt] [datetime2] NOT NULL,
[wEditCount] [int] NOT NULL,
[wFollowDt] [date] NOT NULL,
[wIDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMD_wIDNo] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentMD] ADD CONSTRAINT [PK_eAgentMD] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
