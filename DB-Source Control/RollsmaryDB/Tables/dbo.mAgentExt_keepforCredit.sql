CREATE TABLE [dbo].[mAgentExt_keepforCredit]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOutsideCreditRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroducerCredit] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStopM] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5B1C989E] DEFAULT ('N'),
[wStopMRecoverCount] [int] NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5C10BCD7] DEFAULT ((0)),
[wStopSettleTran] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5D04E110] DEFAULT ('N'),
[wCreditBlackList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wCred__5DF90549] DEFAULT ('N'),
[wLastSettleDt] [datetime2] NULL,
[wLastOverdueSettleDt] [datetime2] NULL,
[wExpCreditAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__mAgentExt__wExpC__5EED2982] DEFAULT ((0)),
[wStopExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__5FE14DBB] DEFAULT ('N'),
[wExpAutoPay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wExpA__60D571F4] DEFAULT ('N'),
[wMarketLevelType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wMark__61C9962D] DEFAULT ('EMPTY'),
[wAccAppFormData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAccAppFormSignRID] [bigint] NULL,
[wSmallAmount] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wSmal__62BDBA66] DEFAULT ('N'),
[wRollSMSUnderAgent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wRoll__63B1DE9F] DEFAULT ('N'),
[wDownloadSunCityApp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wDown__64A602D8] DEFAULT ('N'),
[wSubscribeSunCity] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wSubs__659A2711] DEFAULT ('N'),
[wIntroSunChat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wIntr__668E4B4A] DEFAULT ('N'),
[wDoNotDistrubList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wDoNo__67826F83] DEFAULT ('N'),
[wCardValidFrom] [datetime2] NULL,
[wFirstChoiceMessage] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wFirs__687693BC] DEFAULT ('0'),
[wMembershipClubRemark] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wMemb__696AB7F5] DEFAULT (''),
[wInternalUse] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wInte__6A5EDC2E] DEFAULT ('N'),
[wPlaceOfIssue] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wPlac__6B530067] DEFAULT (''),
[wBindingSunAppTel] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wBind__6C4724A0] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentExt__wUpdD__6D3B48D9] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsSupremacy] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wIsSu__6E2F6D12] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentExt_keepforCredit] ADD CONSTRAINT [PK__mAgentExt_keepforCredit__A23A7F57CEABF2AD] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO
