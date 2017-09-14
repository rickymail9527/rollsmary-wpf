CREATE TABLE [dbo].[mChip] (
    [RowID]              BIGINT        NOT NULL,
    [wCompNo]            INT           CONSTRAINT [DF__mChip__wCompNo__38996AB5] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]        VARCHAR (14)  CONSTRAINT [DF__mChip__wCageCode__398D8EEE] DEFAULT ('') NOT NULL,
    [wChipCode]          VARCHAR (10)  CONSTRAINT [DF__mChip__wChipCode__3A81B327] DEFAULT ('') NOT NULL,
    [wCName]             NVARCHAR (30) CONSTRAINT [DF__mChip__wCName__3B75D760] DEFAULT ('') NOT NULL,
    [wEName]             NVARCHAR (40) CONSTRAINT [DF__mChip__wEName__3C69FB99] DEFAULT ('') NOT NULL,
    [wStatus]            CHAR (2)      CONSTRAINT [DF__mChip__wStatus__3D5E1FD2] DEFAULT ('A') NOT NULL,
    [wTerminateDate]     DATE          NULL,
    [wUpdBy]             BIGINT        NULL,
    [wUpdDt]             DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCurrCodeRelate]    VARCHAR (20)  NULL,
    [wSecretPlayGrpChip] VARCHAR (15)  NULL,
    [wChipType]          VARCHAR (5)   NULL,
    CONSTRAINT [PK__mChip__37A5467C] PRIMARY KEY CLUSTERED ([RowID] ASC)
);









