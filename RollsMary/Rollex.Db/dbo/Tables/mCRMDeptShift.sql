CREATE TABLE [dbo].[mCRMDeptShift] (
    [RowID]          BIGINT        NOT NULL,
    [wDeptRID]       BIGINT        NOT NULL,
    [wName]          NVARCHAR (30) NOT NULL,
    [wStartDateTime] DATETIME2 (7) NOT NULL,
    [wEndDateTime]   DATETIME2 (7) NOT NULL,
    [wStatus]        CHAR (1)      NOT NULL,
    [wLineGrp]       NVARCHAR (10) NOT NULL,
    [wUpdBy]         BIGINT        NOT NULL,
    [wUpdDt]         DATETIME2 (7) NOT NULL,
    CONSTRAINT [PK_mCRMDeptShift] PRIMARY KEY CLUSTERED ([RowID] ASC)
);



