CREATE TABLE [dbo].[eMDContactNotesHist]
(
[RowID] [bigint] NOT NULL,
[wMDContactNotesRid] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eMDContactNotesHist_wCompNo] DEFAULT ((0)),
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotesHist_wRollTranNo] DEFAULT ('0'),
[wSeqNo] [int] NOT NULL,
[wAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFieldIdentity] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAuthIdentity] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotesHist_wAuthIdentity] DEFAULT (''),
[wContactRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOnSiteContactBy] [bigint] NOT NULL,
[wOnSiteRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotesHist_wOnSiteRemark] DEFAULT (''),
[wIsValid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotesHist_wIsValid] DEFAULT ('N'),
[wFollowBy] [bigint] NOT NULL,
[wFollowDt] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wMDAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOnSiteContactDt] [datetime2] NULL,
[wOnSiteContactInputType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFollowInputType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsValidGPS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefRID] [bigint] NOT NULL CONSTRAINT [D_eMDContactNotesHist_wRefRowID] DEFAULT ((0)),
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_eMDContactNotesHist_wRefTable] DEFAULT (''),
[wIsAbsent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotesHist_wIsAbsent] DEFAULT ('N'),
[wAbsentRemark] [nvarchar] (3800) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDContactNotesHist_wAbsentRemark] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[eMDContactNotesHist] ADD CONSTRAINT [PK_eMDContactNotesHist] PRIMARY KEY CLUSTERED ([RowID])
GO
