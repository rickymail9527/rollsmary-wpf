CREATE TABLE [dbo].[eShiftAuth] (
    [RowID]           BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCompNo]         INT           NOT NULL,
    [wCageCodeIn]     VARCHAR (14)  NOT NULL,
    [wLineGrp]        NVARCHAR (10) NULL,
    [wAuthCompNo]     INT           NOT NULL,
    [wAuthCageCodeIn] VARCHAR (14)  CONSTRAINT [DF_eShiftAuth_wAuthCageCodeIn] DEFAULT ('') NOT NULL,
    [wDate]           DATE          NOT NULL,
    [wShift]          CHAR (1)      NOT NULL,
    [wUserRID]        BIGINT        NOT NULL,
    [wUpdBy]          BIGINT        NOT NULL,
    [wUpdDt]          DATETIME2 (7) CONSTRAINT [DF__eShiftAut__wUpdD__135DC465] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK__eShiftAu__FFEE7451312FB51C] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);











