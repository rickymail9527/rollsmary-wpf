CREATE TABLE [dbo].[mHotel] (
    [RowID]       BIGINT          NOT NULL,
    [wCode]       VARCHAR (20)    NOT NULL,
    [wName]       NVARCHAR (100)  NOT NULL,
    [wLangCd]     VARCHAR (10)    CONSTRAINT [DF_mHotel_wLangCd] DEFAULT ('') NOT NULL,
    [wRegion]     VARCHAR (20)    NULL,
    [wDistrictCd] VARCHAR (30)    NULL,
    [wCurrCode]   VARCHAR (6)     NOT NULL,
    [wIsBase]     CHAR (1)        CONSTRAINT [DF_mHotel_wHasAllotment] DEFAULT ('N') NOT NULL,
    [wAddress]    NVARCHAR (1000) CONSTRAINT [DF_mHotel_wAddress] DEFAULT ('') NULL,
    [wRemark]     NVARCHAR (1000) CONSTRAINT [DF_Table1_wRemarks] DEFAULT ('') NULL,
    [wSmsRemark]  NVARCHAR (1000) NULL,
    [wSeqNo]      INT             CONSTRAINT [DF_mHotel_wSeqNo] DEFAULT ((0)) NOT NULL,
    [wStatus]     CHAR (1)        CONSTRAINT [DF_mHotel_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]      DATETIME2 (7)   NOT NULL,
    [wCrtBy]      BIGINT          NOT NULL,
    [wUpdDt]      DATETIME2 (7)   NOT NULL,
    [wUpdBy]      BIGINT          NOT NULL,
    [wEname]      NVARCHAR (100)  DEFAULT ('') NOT NULL,
    [wJname]      NVARCHAR (100)  DEFAULT ('') NOT NULL,
    [wThname]     NVARCHAR (100)  DEFAULT ('') NOT NULL,
    [wKname]      NVARCHAR (100)  DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mHotel] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
CREATE NONCLUSTERED INDEX [PI_mHotel_01]
    ON [dbo].[mHotel]([wRegion] ASC, [wIsBase] ASC, [wStatus] ASC)
    INCLUDE([RowID], [wCode], [wCrtBy], [wCurrCode], [wDistrictCd], [wEname], [wJname], [wKname], [wName], [wSeqNo], [wThname], [wUpdBy], [wUpdDt]);


GO
CREATE NONCLUSTERED INDEX [PI_mHotel_02]
    ON [dbo].[mHotel]([wCode] ASC)
    INCLUDE([wName]);

