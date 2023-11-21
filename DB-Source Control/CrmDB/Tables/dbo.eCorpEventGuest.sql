CREATE TABLE [dbo].[eCorpEventGuest]
(
[RowID] [bigint] NOT NULL,
[wCorpEventRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuestName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wPersonRid] [bigint] NOT NULL CONSTRAINT [DF_eCorpEventGuest_wPersonRid] DEFAULT ((-1)),
[wGuestInvited] [int] NOT NULL CONSTRAINT [DF_eCorpEventGuest_wGuestInvited] DEFAULT ((0)),
[wGuestAttend] [int] NOT NULL CONSTRAINT [DF_eCorpEventGuest_wGuestAttend] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEventGuest_wRemark] DEFAULT (N''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCorpEventGuest_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCfmGuestAttend] [int] NULL
)
GO
ALTER TABLE [dbo].[eCorpEventGuest] ADD CONSTRAINT [PK_eCorpEventGuest] PRIMARY KEY CLUSTERED ([RowID])
GO
