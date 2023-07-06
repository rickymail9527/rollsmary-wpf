CREATE TABLE [dbo].[mAgentExt_keepforCredit]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOutsideCreditRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroducerCredit] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStopM] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wStopMRecoverCount] [int] NOT NULL DEFAULT ((0)),
[wStopSettleTran] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wCreditBlackList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wLastSettleDt] [datetime2] NULL,
[wLastOverdueSettleDt] [datetime2] NULL,
[wExpCreditAmt] [numeric] (18, 4) NULL DEFAULT ((0)),
[wStopExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wExpAutoPay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wMarketLevelType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('EMPTY'),
[wAccAppFormData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAccAppFormSignRID] [bigint] NULL,
[wSmallAmount] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wRollSMSUnderAgent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wDownloadSunCityApp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wSubscribeSunCity] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIntroSunChat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wDoNotDistrubList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wCardValidFrom] [datetime2] NULL,
[wFirstChoiceMessage] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('0'),
[wMembershipClubRemark] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT (''),
[wInternalUse] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wPlaceOfIssue] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT (''),
[wBindingSunAppTel] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[wIsSupremacy] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[mAgentExt_keepforCredit] ADD CONSTRAINT [PK__mAgentExt_keepforCredit__A23A7F57CEABF2AD] PRIMARY KEY CLUSTERED ([wAgentCodeIn])
GO
