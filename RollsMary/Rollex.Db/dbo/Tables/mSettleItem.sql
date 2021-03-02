CREATE TABLE [dbo].[mSettleItem] (
    [RowID]          BIGINT        NOT NULL,
    [wCompNo]        INT           CONSTRAINT [DF__mSettleIt__wComp__182C9B23] DEFAULT ((0)) NOT NULL,
    [wItemCode]      VARCHAR (15)  CONSTRAINT [DF__mSettleIt__wItem__1920BF5C] DEFAULT ('') NOT NULL,
    [wCName]         NVARCHAR (30) CONSTRAINT [DF__mSettleIt__wCNam__1A14E395] DEFAULT ('') NOT NULL,
    [wEName]         NVARCHAR (30) CONSTRAINT [DF__mSettleIt__wENam__1B0907CE] DEFAULT ('') NOT NULL,
    [wItemSign]      SMALLINT      CONSTRAINT [DF__mSettleIt__wItem__1BFD2C07] DEFAULT ((0)) NOT NULL,
    [wNeedSetting]   CHAR (1)      CONSTRAINT [DF__mSettleIt__wNeed__1CF15040] DEFAULT ('') NOT NULL,
    [wNeedChipType]  CHAR (1)      CONSTRAINT [DF__mSettleIt__wNeed__1DE57479] DEFAULT ('') NOT NULL,
    [wNeedRollType]  CHAR (1)      CONSTRAINT [DF__mSettleIt__wNeed__1ED998B2] DEFAULT ('') NOT NULL,
    [wType]          VARCHAR (5)   CONSTRAINT [DF__mSettleIt__wType__1FCDBCEB] DEFAULT ('') NOT NULL,
    [wGroup]         VARCHAR (10)  NULL,
    [wStatus]        CHAR (1)      CONSTRAINT [DF__mSettleIt__wStat__20C1E124] DEFAULT ('A') NOT NULL,
    [wTerminateDate] DATE          NULL,
    [wUpdBy]         BIGINT        NOT NULL,
    [wUpdDt]         DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK__mSettleItem__173876EA] PRIMARY KEY CLUSTERED ([RowID] ASC)
);







