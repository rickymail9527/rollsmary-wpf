CREATE TABLE [dbo].[eMDContactNotes]
(
[RowID] [bigint] NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wRollTranNo] DEFAULT ('0'),
[wAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFieldIdentity] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAuthIdentity] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wAuthIdentity] DEFAULT (''),
[wContactRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOnSiteContactBy] [bigint] NOT NULL,
[wOnSiteRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wOnSiteRemark] DEFAULT (''),
[wIsValid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotes_wIsValid] DEFAULT ('N'),
[wFollowBy] [bigint] NOT NULL,
[wFollowDt] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eMDContactNotes] ADD CONSTRAINT [PK_eMDContactNotes] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
