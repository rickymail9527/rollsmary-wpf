CREATE TABLE [dbo].[eAgentRelation] (
    [RowID]              BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCurDateTime]       DATETIME2 (7) NOT NULL,
    [wCompNo]            INT           NOT NULL,
    [wCageCodeIn]        VARCHAR (14)  NOT NULL,
    [wAgentCodeIn]       VARCHAR (14)  NOT NULL,
    [wRelateAgentCodeIn] VARCHAR (14)  NOT NULL,
    [wRelation]          VARCHAR (30)  NOT NULL,
    [wUpdBy]             BIGINT        NOT NULL,
    [wUpdDt]             DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wStatus]            CHAR (1)      DEFAULT ('A') NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A | T', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentRelation', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Ref in mLookup', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentRelation', @level2type = N'COLUMN', @level2name = N'wRelation';

