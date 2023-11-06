CREATE TABLE [dbo].[ArticleLike]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ArticleRID] [bigint] NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LikedTime] [datetime2] NOT NULL,
[UnlikedTime] [datetime2] NULL,
[IsLiked] [bit] NOT NULL CONSTRAINT [DF_ArticleLike_IsLiked] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[ArticleLike] ADD CONSTRAINT [PK_ArticleLike] PRIMARY KEY CLUSTERED ([RowID])
GO
