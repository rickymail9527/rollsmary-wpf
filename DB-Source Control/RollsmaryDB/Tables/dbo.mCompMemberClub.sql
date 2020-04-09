CREATE TABLE [dbo].[mCompMemberClub]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCompMemberClub] ADD CONSTRAINT [PK_mCompMemberClub] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
