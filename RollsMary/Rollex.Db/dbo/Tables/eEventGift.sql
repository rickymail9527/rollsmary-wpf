CREATE TABLE [dbo].[eEventGift] (
    [RowID]         BIGINT          NOT NULL,
    [wCurDateTime]  DATETIME2 (7)   CONSTRAINT [DF__eEventGif__wCurD__4E186E92] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wEventDtlRid]  BIGINT          NOT NULL,
    [wGiftRid]      BIGINT          NOT NULL,
    [wValue]        NUMERIC (18, 4) NOT NULL,
    [wQuantity]     INT             CONSTRAINT [DF__eEventGif__wQuan__4F0C92CB] DEFAULT ((0)) NOT NULL,
    [wUsedQuantity] INT             CONSTRAINT [DF__eEventGif__wUsed__5000B704] DEFAULT ((0)) NOT NULL,
    [wStatus]       CHAR (1)        NULL,
    [wIsVoid]       CHAR (1)        CONSTRAINT [DF__eEventGif__wIsVo__50F4DB3D] DEFAULT ('N') NOT NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   CONSTRAINT [DF__eEventGif__wUpdD__51E8FF76] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK__eEventGi__FFEE745109E8A1BD] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);



