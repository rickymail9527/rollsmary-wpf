CREATE TABLE [dbo].[eCompWinLossTran] (
    [RowID]        BIGINT        NOT NULL,
    [wCompNo]      INT           CONSTRAINT [DF__eCompWinL__wComp__460C6D1F] DEFAULT ((0)) NOT NULL,
    [wCurDateTime] DATETIME2 (7) CONSTRAINT [DF__eCompWinL__wCurD__47F4B591] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]        DATE          NOT NULL,
    [wUpdBy]       BIGINT        NOT NULL,
    [wUpdDt]       DATETIME2 (7) CONSTRAINT [DF__eCompWinL__wUpdD__48E8D9CA] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCageCodeIn]  VARCHAR (14)  CONSTRAINT [DF_eCompWinLossTran_wCageCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eCompWinLossTran] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
) ON [PRIMARY];





