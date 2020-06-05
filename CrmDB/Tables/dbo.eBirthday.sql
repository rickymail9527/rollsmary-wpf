CREATE TABLE [dbo].[eBirthday]
(
[RowID] [bigint] NOT NULL,
[wVIPPersonRid] [bigint] NOT NULL,
[wYear] [int] NOT NULL,
[wIsLeapMonth] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsLe__182EFD28] DEFAULT ('N'),
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegion] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFollowDeptRid] [bigint] NULL,
[wFollowTeamRid] [bigint] NULL,
[wFollowUsrRid] [bigint] NULL,
[wIsPushWeChat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsPu__19232161] DEFAULT ('N'),
[wIsRefusedContact] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsRe__1A17459A] DEFAULT ('N'),
[wPresetGiftDt] [date] NULL,
[wApprovedStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wAppr__1B0B69D3] DEFAULT ('N'),
[wGiftStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wGift__1BFF8E0C] DEFAULT ('N'),
[wSMSStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wSMSS__1CF3B245] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wStat__1DE7D67E] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBirthday__wCred__1058D136] DEFAULT ((0)),
[wIsNew] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBirthday__wIsNe__349631AC] DEFAULT ('Y')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBirthday] ADD CONSTRAINT [PK__eBirthda__FFEE74517D0CF3C2] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
