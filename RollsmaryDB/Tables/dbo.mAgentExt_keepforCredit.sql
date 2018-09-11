CREATE TABLE [dbo].[mAgentExt_keepforCredit]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOutsideCreditRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroducerCredit] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStopM] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5B1D63F5] DEFAULT ('N'),
[wStopMRecoverCount] [int] NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5C11882E] DEFAULT ((0)),
[wStopSettleTran] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5D05AC67] DEFAULT ('N'),
[wCreditBlackList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wCred__5DF9D0A0] DEFAULT ('N'),
[wLastSettleDt] [datetime2] NULL,
[wLastOverdueSettleDt] [datetime2] NULL,
[wExpCreditAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__mAgentExt__wExpC__5EEDF4D9] DEFAULT ((0)),
[wStopExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5FE21912] DEFAULT ('N'),
[wExpAutoPay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wExpA__60D63D4B] DEFAULT ('N'),
[wMarketLevelType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wMark__61CA6184] DEFAULT ('EMPTY'),
[wAccAppFormData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAccAppFormSignRID] [bigint] NULL,
[wSmallAmount] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wSmal__62BE85BD] DEFAULT ('N'),
[wRollSMSUnderAgent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wRoll__63B2A9F6] DEFAULT ('N'),
[wDownloadSunCityApp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wDown__64A6CE2F] DEFAULT ('N'),
[wSubscribeSunCity] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wSubs__659AF268] DEFAULT ('N'),
[wIntroSunChat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wIntr__668F16A1] DEFAULT ('N'),
[wDoNotDistrubList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wDoNo__67833ADA] DEFAULT ('N'),
[wCardValidFrom] [datetime2] NULL,
[wFirstChoiceMessage] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wFirs__68775F13] DEFAULT ('0'),
[wMembershipClubRemark] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wMemb__696B834C] DEFAULT (''),
[wInternalUse] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wInte__6A5FA785] DEFAULT ('N'),
[wPlaceOfIssue] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wPlac__6B53CBBE] DEFAULT (''),
[wBindingSunAppTel] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wBind__6C47EFF7] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentExt__wUpdD__6D3C1430] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsSupremacy] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wIsSu__6E303869] DEFAULT ('N')
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentExt_keepforCredit] ADD CONSTRAINT [PK__mAgentExt_keepforCredit__A23A7F57CEABF2AD] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [PRIMARY]
GO
