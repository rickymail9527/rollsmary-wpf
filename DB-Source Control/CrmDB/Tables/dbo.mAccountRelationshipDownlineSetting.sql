CREATE TABLE [dbo].[mAccountRelationshipDownlineSetting]
(
[RowID] [bigint] NOT NULL,
[wIsMeetingReminder] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsEventReminder] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsGiftReminder] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGiftRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsInvitationReminder] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsBirthdayReminder] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsProvideRepaymentStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBirthdayMealPresentArrangement] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTargetAchievedGift] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEventInvitation] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWaytoRemind] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWaytoRemindRemarks] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsResponsibleForExpenses] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDownlineAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUplineSettingsType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mAccountRelationshipDownlineSetting] ADD CONSTRAINT [PK_mAccountRelationshipDownlineSettings] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
