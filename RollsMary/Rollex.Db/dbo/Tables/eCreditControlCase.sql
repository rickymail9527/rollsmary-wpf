CREATE TABLE [dbo].[eCreditControlCase] (
    [RowID]          BIGINT        NOT NULL,
    [wAgentCodeIn]   VARCHAR (14)  NOT NULL,
    [wCageCodeIn]    VARCHAR (14)  NOT NULL,
    [wCurDateTime]   DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCloseDateTime] DATETIME2 (7) NULL,
    [wRefNo]         VARCHAR (15)  NOT NULL,
    [wStatus]        CHAR (1)      CONSTRAINT [DF__eCreditCo__wStat__0798A2AC] DEFAULT ('Y') NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A/T', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlCase', @level2type = N'COLUMN', @level2name = N'wStatus';

