CREATE TABLE [dbo].[mCounterItem] (
    [RowID]            BIGINT        NOT NULL,
    [wCompNo]          INT           CONSTRAINT [DF__mCounterI__wComp__239E4DCF] DEFAULT ((0)) NOT NULL,
    [wItemCode]        VARCHAR (15)  CONSTRAINT [DF__mCounterI__wItem__24927208] DEFAULT ('') NOT NULL,
    [wCName]           NVARCHAR (30) CONSTRAINT [DF__mCounterI__wCNam__25869641] DEFAULT ('') NOT NULL,
    [wEName]           NVARCHAR (40) CONSTRAINT [DF__mCounterI__wENam__267ABA7A] DEFAULT ('') NOT NULL,
    [wIsChipType]      CHAR (1)      CONSTRAINT [DF__mCounterI__wIsCh__276EDEB3] DEFAULT ('Y') NOT NULL,
    [wItemType]        VARCHAR (3)   CONSTRAINT [DF__mCounterI__wItem__286302EC] DEFAULT ('') NOT NULL,
    [wNeedInputDetail] CHAR (1)      CONSTRAINT [DF__mCounterI__wNeed__29572725] DEFAULT ('N') NOT NULL,
    [wReferTable]      VARCHAR (15)  CONSTRAINT [DF__mCounterI__wRefe__2A4B4B5E] DEFAULT ('') NULL,
    [wGroupNo]         VARCHAR (2)   CONSTRAINT [DF__mCounterI__wGrou__2B3F6F97] DEFAULT ('') NOT NULL,
    [wStatus]          CHAR (1)      CONSTRAINT [DF__mCounterI__wStat__2C3393D0] DEFAULT ('A') NOT NULL,
    [wTerminateDate]   DATE          NULL,
    [wUpdBy]           BIGINT        NULL,
    [wUpdDt]           DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__mCounterItem__22AA2996] PRIMARY KEY CLUSTERED ([RowID] ASC)
);







