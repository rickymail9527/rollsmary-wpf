CREATE TABLE [dbo].[mBPlayCapitalTypeMap]
(
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalType_Comm] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[mBPlayCapitalTypeMap] ADD CONSTRAINT [PK_mBPlayCapitalTypeMap] PRIMARY KEY CLUSTERED ([wCapitalType], [wCapitalType_Comm])
GO
