CREATE TABLE [dbo].[zResx]
(
[wCode] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChineseVal] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEnglishVal] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[zResx] ADD PRIMARY KEY CLUSTERED ([wCode])
GO
