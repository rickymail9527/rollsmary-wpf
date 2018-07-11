CREATE TABLE [dbo].[eEventGift]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eEventGif__wCurD__4E186E92] DEFAULT ([dbo].[fnUTC8Now]()),
[wEventDtlRid] [bigint] NOT NULL,
[wGiftRid] [bigint] NOT NULL,
[wValue] [numeric] (18, 4) NOT NULL,
[wQuantity] [int] NOT NULL CONSTRAINT [DF__eEventGif__wQuan__4F0C92CB] DEFAULT ((0)),
[wUsedQuantity] [int] NOT NULL CONSTRAINT [DF__eEventGif__wUsed__5000B704] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eEventGif__wIsVo__50F4DB3D] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eEventGif__wUpdD__51E8FF76] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eEventGift] ADD CONSTRAINT [PK__eEventGi__FFEE745109E8A1BD] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
