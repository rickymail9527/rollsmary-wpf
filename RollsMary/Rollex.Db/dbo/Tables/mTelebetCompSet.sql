CREATE TABLE [dbo].[mTelebetCompSet] (
    [RowID]            BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCompNo]          INT           CONSTRAINT [DF_mTelebetCompSet_wCompNo] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]      VARCHAR (14)  CONSTRAINT [DF_mTelebetCompSet_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wCName]           NVARCHAR (50) CONSTRAINT [DF_mTelebetCompSet_wCName] DEFAULT (N'') NOT NULL,
    [wZoneCD]          VARCHAR (5)   CONSTRAINT [DF_mTelebetCompSet_wZoneCD] DEFAULT ('') NOT NULL,
    [wExtNo]           VARCHAR (40)  CONSTRAINT [DF_mTelebetCompSet_wExtNo] DEFAULT ('') NOT NULL,
    [wExtNoMappingURL] VARCHAR (100) CONSTRAINT [DF_mTelebetCompSet_wExtNoMappingURL] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mTelebetCompSet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

