CREATE TABLE [dbo].[eEventGift]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eEventGif__wCurD__3F5F6F90] DEFAULT ([dbo].[fnUTC8Now]()),
[wEventDtlRid] [bigint] NOT NULL,
[wGiftRid] [bigint] NOT NULL,
[wValue] [numeric] (18, 4) NOT NULL,
[wQuantity] [int] NOT NULL CONSTRAINT [DF__eEventGif__wQuan__405393C9] DEFAULT ((0)),
[wUsedQuantity] [int] NOT NULL CONSTRAINT [DF__eEventGif__wUsed__4147B802] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eEventGif__wIsVo__423BDC3B] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eEventGif__wUpdD__51E8FF76] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eEventGift] ADD CONSTRAINT [PK__eEventGi__FFEE7451F7913138] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
