CREATE TABLE [dbo].[eCorpEventAgent]
(
[RowID] [bigint] NOT NULL,
[wCorpEventRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wResponseType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuestInvited] [int] NOT NULL CONSTRAINT [DF_eCorpEventAgent_wGuestInvited] DEFAULT ((0)),
[wGuestAttend] [int] NOT NULL CONSTRAINT [DF_eCorpEventAgent_wGuestAttend] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEventAgent_wRemark] DEFAULT (N''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEventAgent_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCfmGuestAttend] [int] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCorpEventAgent] ADD CONSTRAINT [PK_eCorpEventAgent_1] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
