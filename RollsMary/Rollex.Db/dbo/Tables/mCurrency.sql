CREATE TABLE [dbo].[mCurrency] (
    [RowID]       BIGINT        NOT NULL,
    [wCompNo]     INT           NOT NULL,
    [wCageCodeIn] VARCHAR (14)  NOT NULL,
    [wCurrCode]   VARCHAR (3)   CONSTRAINT [DF__mCurrency__wCurr__49C3F6B7] DEFAULT ('') NOT NULL,
    [wCName]      NVARCHAR (20) CONSTRAINT [DF__mCurrency__wCNam__4AB81AF0] DEFAULT ('') NOT NULL,
    [wEName]      NVARCHAR (20) CONSTRAINT [DF__mCurrency__wENam__4BAC3F29] DEFAULT ('') NOT NULL,
    [wUpdBy]      BIGINT        NULL,
    [wUpdDt]      DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__mCurrency__46E78A0C] PRIMARY KEY CLUSTERED ([RowID] ASC)
);









