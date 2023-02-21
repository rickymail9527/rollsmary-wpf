CREATE TABLE [dbo].[eCompShift] (
    [RowID]          BIGINT        NOT NULL,
    [wCompNo]        INT           NULL,
    [wCageCodeIn]    VARCHAR (14)  NULL,
    [wDate]          DATE          NULL,
    [wShift]         CHAR (1)      NULL,
    [wStartDateTime] DATETIME2 (7) NULL,
    [wEndDateTime]   DATETIME2 (7) NULL,
    [wComplete]      TINYINT       NULL,
    [wUpdBy]         BIGINT        NULL,
    [wUpdDt]         DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wLineGrp]       NVARCHAR (10) NULL,
    CONSTRAINT [PK_eChangeShift] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














GO



GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eCompShift05]
    ON [dbo].[eCompShift]([wComplete] ASC, [wDate] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eCompShift03]
    ON [dbo].[eCompShift]([wCompNo] ASC, [wLineGrp] ASC)
    INCLUDE([wCageCodeIn], [wDate], [wShift]) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eCompShift02]
    ON [dbo].[eCompShift]([wCompNo] ASC, [wStartDateTime] ASC, [wEndDateTime] ASC, [wLineGrp] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eCompShift01]
    ON [dbo].[eCompShift]([wCompNo] ASC, [wDate] ASC) WITH (DATA_COMPRESSION = PAGE);

