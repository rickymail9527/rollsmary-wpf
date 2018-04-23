CREATE TABLE [dbo].[mDistrict] (
    [RowID]   BIGINT        NOT NULL,
    [wCode]   VARCHAR (30)  NOT NULL,
    [wRegion] VARCHAR (30)  NOT NULL,
    [wName]   NVARCHAR (50) NOT NULL,
    [wSeqNo]  INT           CONSTRAINT [DF_mDistrict_wSeqNo] DEFAULT ((0)) NOT NULL,
    [wStatus] CHAR (1)      CONSTRAINT [DF_mDistrict_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]  DATETIME2 (7) NOT NULL,
    [wCrtBy]  BIGINT        NOT NULL,
    [wUpdDt]  DATETIME2 (7) NOT NULL,
    [wUpdBy]  BIGINT        NOT NULL,
    CONSTRAINT [PK_mDistrict] PRIMARY KEY CLUSTERED ([RowID] ASC),
    CONSTRAINT [IX_mDistrict] UNIQUE NONCLUSTERED ([wCode] ASC)
);

