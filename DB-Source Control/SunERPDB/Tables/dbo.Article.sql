CREATE TABLE [dbo].[Article]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_Article_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[StartShowTime] [datetime2] NOT NULL,
[EndShowTime] [datetime2] NOT NULL,
[SeqNo] [int] NOT NULL,
[IsShown] [bit] NOT NULL,
[IsBanner] [bit] NOT NULL,
[IsPopup] [bit] NOT NULL,
[IsPublic] [bit] NOT NULL,
[LikeCount] [int] NOT NULL,
[ShareCount] [int] NOT NULL,
[ShowType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Article_ShowType] DEFAULT ('ALL'),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Article_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_Article_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_Article_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[Article] ADD CONSTRAINT [PK_Article] PRIMARY KEY CLUSTERED ([RowID])
GO
