CREATE TABLE [dbo].[mEventRule]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDesc] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckQuery] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCalQuery] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mEventRul__wStat__043EA9C2] DEFAULT ('A'),
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mEventRule] ADD CONSTRAINT [PK__mEventRu__FFEE74515D6C33C1] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
