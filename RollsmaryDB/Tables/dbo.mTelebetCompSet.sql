CREATE TABLE [dbo].[mTelebetCompSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_mTelebetCompSet_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTelebetCompSet_wCageCodeIn] DEFAULT (''),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTelebetCompSet_wCName] DEFAULT (N''),
[wZoneCD] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTelebetCompSet_wZoneCD] DEFAULT (''),
[wExtNo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTelebetCompSet_wExtNo] DEFAULT (''),
[wExtNoMappingURL] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTelebetCompSet_wExtNoMappingURL] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mTelebetCompSet] ADD CONSTRAINT [PK_mTelebetCompSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
