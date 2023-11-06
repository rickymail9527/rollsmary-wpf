CREATE TABLE [dbo].[mFloorPlan] (
    [RowID]       BIGINT        IDENTITY (1, 1) NOT NULL,
    [wRefRID]     BIGINT        NOT NULL,
    [wCompNo]     INT           NOT NULL,
    [wCageCodeIn] VARCHAR (14)  CONSTRAINT [DF_mFloorPlan_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wType]       VARCHAR (50)  NOT NULL,
    [wName]       VARCHAR (50)  NULL,
    [wLeft]       INT           NOT NULL,
    [wTop]        INT           NOT NULL,
    [wRotation]   INT           NOT NULL,
    [wStatus]     VARCHAR (10)  NOT NULL,
    [wWidth]      INT           NULL,
    [wHeight]     INT           NULL,
    [wUpdBy]      BIGINT        NULL,
    [wUpdDt]      DATETIME2 (7) NULL,
    [wObjectId]   BIGINT        NULL
) ON [PRIMARY];





