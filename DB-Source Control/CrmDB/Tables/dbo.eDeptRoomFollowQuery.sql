CREATE TABLE [dbo].[eDeptRoomFollowQuery]
(
[RowID] [bigint] NOT NULL,
[wUserRID] [bigint] NOT NULL,
[wFollowUserRID] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[eDeptRoomFollowQuery] ADD CONSTRAINT [PK__eDeptRoo__FFEE7451D695B959] PRIMARY KEY CLUSTERED  ([RowID])
GO
