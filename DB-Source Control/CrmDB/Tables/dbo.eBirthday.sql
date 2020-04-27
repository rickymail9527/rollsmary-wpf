CREATE TABLE [dbo].[eBirthday]
(
[RowID] [bigint] NOT NULL,
[wVIPPersonRid] [bigint] NOT NULL,
[wYear] [int] NOT NULL,
[wIsLeapMonth] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsLe__6662976A] DEFAULT ('N'),
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegion] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFollowDeptRid] [bigint] NULL,
[wFollowTeamRid] [bigint] NULL,
[wFollowUsrRid] [bigint] NULL,
[wIsPushWeChat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsPu__6756BBA3] DEFAULT ('N'),
[wIsRefusedContact] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsRe__684ADFDC] DEFAULT ('N'),
[wPresetGiftDt] [date] NULL,
[wApprovedStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wAppr__693F0415] DEFAULT ('N'),
[wGiftStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wGift__6A33284E] DEFAULT ('N'),
[wSMSStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wSMSS__6B274C87] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wStat__6C1B70C0] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBirthday__wCred__1058D136] DEFAULT ((0)),
[wIsNew] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsNe__1493766E] DEFAULT ('Y')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBirthday] ADD CONSTRAINT [PK__eBirthda__FFEE7451920F1848] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
