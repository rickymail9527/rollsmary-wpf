CREATE TABLE [dbo].[eCreditControlAssess] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCageCodeIn]  VARCHAR (14)    NOT NULL,
    [wCurDateTime] DATETIME2 (0)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]        DATE            NOT NULL,
    [wDept]        VARCHAR (15)    NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wRefNo]       VARCHAR (15)    NOT NULL,
    [wRemark]      NVARCHAR (2000) NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (0)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wStatus]      CHAR (1)        CONSTRAINT [DF_eCreditControlAssess_wStatus] DEFAULT ('A') NOT NULL,
    [wAssessors]   NVARCHAR (20)   NULL,
    [wLocation]    NVARCHAR (30)   NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Ref by CC Case', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlAssess', @level2type = N'COLUMN', @level2name = N'wRefNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Dept', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlAssess', @level2type = N'COLUMN', @level2name = N'wDept';

