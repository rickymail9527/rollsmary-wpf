CREATE TABLE [dbo].[mPersonMemberCard]
(
[RowID] [bigint] NOT NULL,
[wPersonRID] [bigint] NOT NULL,
[wCardType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPersonMemberCard_wCardType] DEFAULT (''),
[wCardNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPersonMemberCard_wCardNo] DEFAULT (''),
[wExpiryDate] [date] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mPersonMemberCard] ADD CONSTRAINT [PK_mPersonMemberCard] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
