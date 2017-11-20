CREATE TABLE [dbo].[eIOUPenaltyDtl] (
    [RowID]          BIGINT          IDENTITY (1, 1) NOT NULL,
    [wPenaltyRID]    BIGINT          NULL,
    [wYearMth]       VARCHAR (6)     NULL,
    [wDate]          DATE            NULL,
    [wIOURid]        BIGINT          NULL,
    [wBFRemain]      NUMERIC (18, 4) NULL,
    [wRtnAmt]        NUMERIC (18, 4) NULL,
    [wRtnDate]       DATE            NULL,
    [wPenaltyDays]   INT             NULL,
    [wPenaltyRate]   NUMERIC (18, 4) NULL,
    [wCurPenalty]    NUMERIC (18, 4) NULL,
    [wRemainAmt]     NUMERIC (18, 4) NULL,
    [wStatus]        VARCHAR (5)     NULL,
    [wUpdBy]         BIGINT          NULL,
    [wUpdDt]         DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wType]          VARCHAR (5)     NULL,
    [wMType]         VARCHAR (10)    NULL,
    [wCurrCode]      VARCHAR (3)     NULL,
    [wFxRate]        NUMERIC (12, 6) NULL,
    [wBFRemainHKD]   NUMERIC (18, 4) NULL,
    [wRtnAmtHKD]     NUMERIC (18, 4) NULL,
    [wCurPenaltyHKD] NUMERIC (18, 4) NULL,
    [wRemainAmtHKD]  NUMERIC (18, 4) NULL,
    [wCurPenaltyRtn] NUMERIC (18, 4) NULL,
    CONSTRAINT [PK_eIOUPenaltyDtl] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);


















GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyDtl03]
    ON [dbo].[eIOUPenaltyDtl]([wStatus] ASC, [wType] ASC)
    INCLUDE([wCurPenaltyHKD], [wIOURid], [wPenaltyRID], [wYearMth]);


GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyDtl02]
    ON [dbo].[eIOUPenaltyDtl]([wPenaltyRID] ASC, [wStatus] ASC, [wType] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyDtl01]
    ON [dbo].[eIOUPenaltyDtl]([wStatus] ASC, [wType] ASC, [wMType] ASC, [wYearMth] ASC)
    INCLUDE([wBFRemain], [wCurPenalty], [wPenaltyDays], [wPenaltyRate], [wPenaltyRID], [wRemainAmt], [wRtnAmt], [wRtnDate]) WITH (DATA_COMPRESSION = PAGE);

