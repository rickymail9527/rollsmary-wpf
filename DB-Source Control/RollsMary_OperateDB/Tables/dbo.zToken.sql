CREATE TABLE [dbo].[zToken]
(
[wRowId] [int] NOT NULL IDENTITY(1, 1),
[wToken] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDtCrt] [datetime2] NULL,
[wDtLstUsed] [datetime2] NULL,
[wValid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zToken__wValid__1AF3F935] DEFAULT ('Y'),
[wUsrId] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParam] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[zToken] ADD CONSTRAINT [PK_zToken] PRIMARY KEY CLUSTERED  ([wRowId]) ON [OLTP_DFG]
GO
