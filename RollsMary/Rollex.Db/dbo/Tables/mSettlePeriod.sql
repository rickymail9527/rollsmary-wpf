CREATE TABLE [dbo].[mSettlePeriod] (
    [RowID]          BIGINT        NOT NULL,
    [wCompNo]        INT           CONSTRAINT [DF__mSettlePe__wComp__314D4EA8] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]    VARCHAR (14)  CONSTRAINT [DF_mSettlePeriod_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wPeriodCodeIn]  VARCHAR (14)  NOT NULL,
    [wYear]          VARCHAR (4)   CONSTRAINT [DF__mSettlePe__wYear__3335971A] DEFAULT ('') NOT NULL,
    [wMonth]         VARCHAR (2)   CONSTRAINT [DF__mSettlePe__wMont__3429BB53] DEFAULT ('') NOT NULL,
    [wPeriod]        VARCHAR (2)   CONSTRAINT [DF__mSettlePe__wPeri__351DDF8C] DEFAULT ('') NOT NULL,
    [wStartDate]     DATE          NOT NULL,
    [wEndDate]       DATE          NOT NULL,
    [wStartDateTime] DATETIME2 (7) NULL,
    [wEndDateTime]   DATETIME2 (7) NULL,
    [wUpdBy]         BIGINT        NOT NULL,
    [wUpdDt]         DATETIME2 (7) CONSTRAINT [DF__mSettlePe__wUpdD__009FF5AC] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK__mSettlePeriod__30592A6F] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




















GO



GO



GO



GO
CREATE NONCLUSTERED INDEX [PK_Period]
    ON [dbo].[mSettlePeriod]([wCompNo] ASC, [wPeriodCodeIn] ASC, [wYear] ASC, [wMonth] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_mSettlePeriod02]
    ON [dbo].[mSettlePeriod]([wCompNo] ASC, [wStartDateTime] ASC, [wEndDateTime] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_mSettlePeriod01]
    ON [dbo].[mSettlePeriod]([wCompNo] ASC, [wStartDate] ASC, [wEndDate] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_mSettlePeriod_wStartDate_RowID_wCompNo_wPeriodCodeIn_wYear_wMonth_wPeriod_wEndDate_wUpdBy_wUpdDt]
    ON [dbo].[mSettlePeriod]([wStartDate] ASC)
    INCLUDE([RowID], [wCompNo], [wEndDate], [wMonth], [wPeriod], [wPeriodCodeIn], [wUpdBy], [wUpdDt], [wYear]);

