CREATE TABLE [dbo].[mIISComp]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mIISComp] ADD CONSTRAINT [PK_mIISComp] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
