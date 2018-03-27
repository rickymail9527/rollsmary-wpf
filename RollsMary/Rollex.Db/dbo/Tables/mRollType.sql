CREATE TABLE [dbo].[mRollType] (
    [RowID]          BIGINT        NOT NULL,
    [wCompNo]        INT           CONSTRAINT [DF__mRollType__wComp__6754599E] DEFAULT ((0)) NOT NULL,
    [wRollTypeCode]  VARCHAR (5)   CONSTRAINT [DF__mRollType__wRollTypeCode] DEFAULT ('') NOT NULL,
    [wCName]         NVARCHAR (30) CONSTRAINT [DF__mRollType__wCNam__693CA210] DEFAULT ('') NOT NULL,
    [wEName]         NVARCHAR (30) CONSTRAINT [DF__mRollType__wENam__6A30C649] DEFAULT ('') NOT NULL,
    [wStatus]        CHAR (1)      CONSTRAINT [DF__mRollType__wStat__6B24EA82] DEFAULT ('') NOT NULL,
    [wMain]          SMALLINT      CONSTRAINT [DF__mRollType__wMain__0D1184E0] DEFAULT ((0)) NULL,
    [wTerminateDate] DATE          NULL,
    [wUpdBy]         BIGINT        NULL,
    [wUpdDt]         DATETIME2 (7) NULL,
    CONSTRAINT [PK__mRollType__66603565] PRIMARY KEY CLUSTERED ([RowID] ASC)
);



