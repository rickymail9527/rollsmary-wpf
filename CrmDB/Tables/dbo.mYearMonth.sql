CREATE TABLE [dbo].[mYearMonth]
(
[wType] [char] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [int] NOT NULL,
[wMonth] [int] NOT NULL,
[wIsLeapMonth] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDaysOfMonth] [int] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mYearMonth] ADD CONSTRAINT [PK__mYearMon__F45E0A68E22348A5] PRIMARY KEY CLUSTERED  ([wType], [wYear], [wMonth], [wIsLeapMonth]) ON [CRM_DATA]
GO
