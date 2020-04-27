CREATE TABLE [dbo].[mVersion] (
    [RowID]        BIGINT        IDENTITY (1, 1) NOT NULL,
    [wVersion]     VARCHAR (50)  NOT NULL,
    [wForceUpdate] CHAR (1)      CONSTRAINT [DF_mVersion_wForceUpdate] DEFAULT ('N') NOT NULL,
    [wType]        VARCHAR (50)  NOT NULL,
    [wUpdDt]       DATETIME2 (7) CONSTRAINT [DF__mVersion__wUpdDt__06BB23BA] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL
);





