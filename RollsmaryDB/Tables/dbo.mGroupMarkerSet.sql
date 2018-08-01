CREATE TABLE [dbo].[mGroupMarkerSet]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mGroupMarkerSet_wAgentCodeIn] DEFAULT (''),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_mGroupMarkerSet_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mGroupMarkerSet_wCageCodeIn] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mGroupMarkerSet_wCurrCode] DEFAULT (''),
[wProfitRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_mGroupMarkerSet_wProfitRate] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mGroupMarkerSet_wStatus] DEFAULT ('O'),
[wUpdby] [bigint] NOT NULL CONSTRAINT [DF_mGroupMarkerSet_wUpdby] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mGroupMarkerSet] ADD CONSTRAINT [PK_mGroupMarkerSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
