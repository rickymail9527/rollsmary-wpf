CREATE TABLE [dbo].[mGift]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__mGift__wCurDateT__4CB96AAE] DEFAULT ([dbo].[fnUTC8Now]()),
[wValue] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mGift__wValue__4DAD8EE7] DEFAULT ((0)),
[wGiftType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mGift__wStatus__4EA1B320] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mGift__wUpdDt__4F95D759] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mGift] ADD CONSTRAINT [PK_mGift] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
