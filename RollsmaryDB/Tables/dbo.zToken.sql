CREATE TABLE [dbo].[zToken]
(
[wRowId] [int] NOT NULL IDENTITY(1, 1),
[wToken] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDtCrt] [datetime2] NULL,
[wDtLstUsed] [datetime2] NULL,
[wValid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_zToken_wValid] DEFAULT ('Y'),
[wUsrId] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParam] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[zToken] ADD CONSTRAINT [PK_zToken] PRIMARY KEY CLUSTERED  ([wRowId]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [missing_index_144294_144293_zToken] ON [dbo].[zToken] ([wToken], [wValid]) ON [PRIMARY]
GO
