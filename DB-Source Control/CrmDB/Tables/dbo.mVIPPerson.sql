CREATE TABLE [dbo].[mVIPPerson]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPersonName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wPersonIdentity] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGender] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAuthorizerAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthorizerIdentity] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelationship] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOtherRelationship] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBirthDate] [date] MASKED WITH (FUNCTION = 'default()') NOT NULL,
[wCalendarType] [char] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [int] MASKED WITH (FUNCTION = 'default()') NOT NULL,
[wMonth] [int] MASKED WITH (FUNCTION = 'default()') NOT NULL,
[wDay] [int] MASKED WITH (FUNCTION = 'default()') NOT NULL,
[wIsLeapMonth] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wIsLe__5CD92D30] DEFAULT ('N'),
[wContactWay] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelNumber] [nvarchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wWhatsappNumber] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wWeChatNumber] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wWeChatName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wBudgetRatio] [numeric] (18, 4) NULL,
[wIsWeChatVerify] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wIsWe__5EC175A2] DEFAULT ('N'),
[wIsPresentGift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wIsPr__5FB599DB] DEFAULT ('Y'),
[wIsAuthorizer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wIsAu__60A9BE14] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wStatusRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSource] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wSour__0C1E2BFE] DEFAULT ('001'),
[wIsRefusedContact] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wIsRe__1E3CDC39] DEFAULT ('N'),
[wVIPPersonStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wVIPP__37088A03] DEFAULT ('A')
)
GO
ALTER TABLE [dbo].[mVIPPerson] ADD CONSTRAINT [PK__mVIPPers__FFEE7451B1DD8155] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [IX_wAgentCodeIn] ON [dbo].[mVIPPerson] ([wAgentCodeIn])
GO
CREATE NONCLUSTERED INDEX [IX_wAuthorizerAgentCodeIn] ON [dbo].[mVIPPerson] ([wAuthorizerAgentCodeIn])
GO
