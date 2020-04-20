CREATE TABLE [test].[mVIPPerson]
(
[wRowNum] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCode_Old] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAssitant] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPersonIdentity] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelationShip] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSex] [nvarchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPersonName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWeChat] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWeChatName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWhatsApp] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCalendarType] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYear] [int] NULL,
[wMonth] [int] NULL,
[wDay] [int] NULL,
[wMonthDay] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBudgetRatio] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSourceCd] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOtherRelationShip] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthorizerAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthIdentity] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mVIPPerso__wStat__3E74A1A1] DEFAULT ('A')
) ON [CRM_DATA]
GO
ALTER TABLE [test].[mVIPPerson] ADD CONSTRAINT [PK_mVIPPerson] PRIMARY KEY CLUSTERED  ([wRowNum]) ON [CRM_DATA]
GO
