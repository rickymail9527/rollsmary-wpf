CREATE TABLE [dbo].[ePlaceShift] (
    [RowID]        BIGINT        NOT NULL,
    [wCompNo]      INT           NOT NULL,
    [wCageCodeIn]  VARCHAR (14)  NOT NULL,
    [wDate]        DATE          NOT NULL,
    [wEndDateTime] DATETIME2 (7) NULL,
    [wComplete]    SMALLINT      NULL,
    [wUpdBy]       BIGINT        NULL,
    [wUpdDt]       DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK_ePlaceShift] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);












GO
CREATE CLUSTERED INDEX [PI_ePlaceShift_Clus]
    ON [dbo].[ePlaceShift]([wDate] ASC, [wCompNo] ASC) WITH (DATA_COMPRESSION = PAGE);

