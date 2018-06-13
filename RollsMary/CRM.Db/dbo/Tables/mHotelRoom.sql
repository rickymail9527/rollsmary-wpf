CREATE TABLE [dbo].[mHotelRoom] (
    [RowID]     BIGINT         NOT NULL,
    [wHotelRid] BIGINT         NOT NULL,
    [wCode]     VARCHAR (30)   NOT NULL,
    [wName]     NVARCHAR (200) CONSTRAINT [DF_mHotelRoom_wName] DEFAULT ('') NOT NULL,
    [wLangCd]   NVARCHAR (10)  CONSTRAINT [DF_mHotelRoom_wLangCd] DEFAULT ('') NOT NULL,
    [wRemarks]  NVARCHAR (500) CONSTRAINT [DF_mHotelRoom_wRemarks] DEFAULT ('') NOT NULL,
    [wSeqNo]    INT            CONSTRAINT [DF_mHotelRoom_wSeqNo] DEFAULT ((0)) NOT NULL,
    [wStatus]   CHAR (1)       CONSTRAINT [DF_Table1_wStatuc] DEFAULT ('A') NOT NULL,
    [wCrtDt]    DATETIME2 (7)  NOT NULL,
    [wCrtBy]    BIGINT         NOT NULL,
    [wUpdDt]    DATETIME2 (7)  NOT NULL,
    [wUpdBy]    BIGINT         NOT NULL,
    [wEname]    NVARCHAR (100) DEFAULT ('') NOT NULL,
    [wJname]    NVARCHAR (100) DEFAULT ('') NOT NULL,
    [wThname]   NVARCHAR (100) DEFAULT ('') NOT NULL,
    [wKname]    NVARCHAR (100) DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mHotelRoom] PRIMARY KEY CLUSTERED ([RowID] ASC),
    CONSTRAINT [FK_mHotelRoom_mHotel] FOREIGN KEY ([wHotelRid]) REFERENCES [dbo].[mHotel] ([RowID])
);







