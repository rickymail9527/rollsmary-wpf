CREATE TABLE [dbo].[mGroupMarkerSet]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mGroupMar__wAgen__5860F2DB] DEFAULT (''),
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mGroupMar__wComp__59551714] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mGroupMar__wCage__5A493B4D] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mGroupMar__wCurr__5B3D5F86] DEFAULT (''),
[wProfitRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mGroupMar__wProf__5C3183BF] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mGroupMar__wStat__5D25A7F8] DEFAULT ('O'),
[wUpdby] [bigint] NOT NULL CONSTRAINT [DF__mGroupMar__wUpdb__5E19CC31] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mGroupMarkerSet] ADD CONSTRAINT [PK_mGroupMarkerSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
