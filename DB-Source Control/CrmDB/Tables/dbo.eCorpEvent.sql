CREATE TABLE [dbo].[eCorpEvent]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEvent_wName] DEFAULT (''),
[wCategory] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSubCategory] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEvent_wSubCategory] DEFAULT (''),
[wStartDt] [datetime2] NOT NULL CONSTRAINT [DF_eCorpEvent_wStartDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wEndDt] [datetime2] NOT NULL CONSTRAINT [DF_eCorpEvent_wEndDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsCharged] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEvent_wIsCharged] DEFAULT ('"N'''),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEvent_wRemark] DEFAULT (N''),
[wGuestInvited] [int] NOT NULL CONSTRAINT [DF_eCorpEvent_wGuestInvited] DEFAULT ((0)),
[wGuestAttend] [int] NOT NULL CONSTRAINT [DF_eCorpEvent_wGuestAttend] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEvent_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCfmGuestAttend] [int] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCorpEvent] ADD CONSTRAINT [PK_eCorpEvent] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
