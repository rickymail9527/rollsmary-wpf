CREATE TABLE [dbo].[mTelebetCompSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mTelebetC__wComp__33AE9119] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTelebetC__wCage__34A2B552] DEFAULT (''),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTelebetC__wCNam__3596D98B] DEFAULT (N''),
[wZoneCD] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTelebetC__wZone__368AFDC4] DEFAULT (''),
[wExtNo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTelebetC__wExtN__377F21FD] DEFAULT (''),
[wExtNoMappingURL] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTelebetC__wExtN__38734636] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mTelebetCompSet] ADD CONSTRAINT [PK_mTelebetCompSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
