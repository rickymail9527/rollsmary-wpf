CREATE TABLE [dbo].[eCRMCounterShift] (
    [RowID]         BIGINT         NOT NULL,
    [wDate]         DATE           NOT NULL,
    [wDeptShiftRID] BIGINT         NOT NULL,
    [wCounterRID]   BIGINT         NOT NULL,
    [wRemark]       NVARCHAR (500) NOT NULL,
    [wLineGrp]      NVARCHAR (10)  NOT NULL,
    [wCreateBy]     BIGINT         NOT NULL,
    [wCreateDt]     DATETIME2 (7)  NOT NULL,
    [wUpdBy]        BIGINT         NOT NULL,
    [wUpdDt]        DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_eCRMCounterShift] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場管mCRMCounter.RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCRMCounterShift', @level2type = N'COLUMN', @level2name = N'wCounterRID';

