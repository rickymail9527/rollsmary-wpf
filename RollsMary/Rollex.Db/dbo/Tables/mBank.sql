CREATE TABLE [dbo].[mBank] (
    [RowID]       BIGINT        NOT NULL,
    [wCompNo]     INT           CONSTRAINT [DF__mBank__wCompNo__412EB0B6] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn] VARCHAR (14)  CONSTRAINT [DF__mBank__wCageCode__4222D4EF] DEFAULT ('') NULL,
    [wBankCode]   VARCHAR (15)  CONSTRAINT [DF__mBank__wBankCode__4316F928] DEFAULT ('') NOT NULL,
    [wCName]      NVARCHAR (30) CONSTRAINT [DF__mBank__wCName__440B1D61] DEFAULT ('') NOT NULL,
    [wEName]      NVARCHAR (40) CONSTRAINT [DF__mBank__wEName__44FF419A] DEFAULT ('') NULL,
    [wUpdBy]      BIGINT        NULL,
    [wUpdDt]      DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__mBank__403A8C7D] PRIMARY KEY CLUSTERED ([RowID] ASC)
);







