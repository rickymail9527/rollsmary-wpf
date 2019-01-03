CREATE TABLE [dbo].[mCage] (
    [RowID]          BIGINT        NOT NULL,
    [wCompNo]        INT           CONSTRAINT [DF__mCage__wCompNo__3F9B6DFF] DEFAULT ((0)) NOT NULL,
    [wCageCode]      VARCHAR (50)  CONSTRAINT [DF__mCage__wCageCode__408F9238] DEFAULT ('') NOT NULL,
    [wCageCodeIn]    VARCHAR (14)  NOT NULL,
    [wCName]         NVARCHAR (30) CONSTRAINT [DF__mCage__wCName__4277DAAA] DEFAULT ('') NOT NULL,
    [wEName]         NVARCHAR (40) CONSTRAINT [DF__mCage__wEName__436BFEE3] DEFAULT ('') NOT NULL,
    [wStatus]        CHAR (1)      CONSTRAINT [DF__mCage__wStatus__4460231C] DEFAULT ('A') NOT NULL,
    [wTerminateDate] DATE          NULL,
    [wUpdBy]         BIGINT        NULL,
    [wUpdDt]         DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShortName]     NVARCHAR (10) CONSTRAINT [DF_mCage_wShortName] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__mCage__3EA749C6] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);









