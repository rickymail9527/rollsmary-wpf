CREATE TABLE [dbo].[mCreditDaySet]
(
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreditDay] [int] NOT NULL,
[wIsDefault] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCreditDaySet_wIsDefault] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mCreditDaySet] ADD CONSTRAINT [PK_mCreditDaySet] PRIMARY KEY CLUSTERED  ([wLocation], [wAgentType], [wCurrCode], [wRollSource]) ON [PRIMARY]
GO
