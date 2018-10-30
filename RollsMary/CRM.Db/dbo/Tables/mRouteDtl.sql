CREATE TABLE [dbo].[mRouteDtl] (
    [RowID]       BIGINT        NOT NULL,
    [wRouteRid]   BIGINT        NOT NULL,
    [wCheckPoint] NVARCHAR (50) CONSTRAINT [DF_mRouteDtl_wCheckPoint] DEFAULT ('') NOT NULL,
    [wIsOneWay]   CHAR (1)      CONSTRAINT [DF_mRouteDtl_wIsOneWay] DEFAULT ('N') NOT NULL,
    [wSeqNo]      INT           CONSTRAINT [DF_mRouteDtl_wSeqNo] DEFAULT ((1)) NOT NULL,
    [wCrtDt]      DATETIME2 (7) NOT NULL,
    [wCrtBy]      BIGINT        NOT NULL,
    [wUpdDt]      DATETIME2 (7) NOT NULL,
    [wUpdBy]      BIGINT        NOT NULL,
    CONSTRAINT [PK_mRouteDtl] PRIMARY KEY CLUSTERED ([RowID] ASC),
    CONSTRAINT [FK_mRouteDtl_mRoute] FOREIGN KEY ([wRouteRid]) REFERENCES [dbo].[mRoute] ([RowID])
);

