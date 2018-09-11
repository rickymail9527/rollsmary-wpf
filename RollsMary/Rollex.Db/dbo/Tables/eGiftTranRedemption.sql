CREATE TABLE [dbo].[eGiftTranRedemption] (
    [RowID]        BIGINT          NOT NULL,
    [wCurDateTime] DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wEventDtlRid] BIGINT          NOT NULL,
    [wGiftRid]     BIGINT          NOT NULL,
    [wValue]       NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wIsVoid]      CHAR (1)        DEFAULT ('N') NOT NULL,
    CONSTRAINT [eGiftTranRedemption_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

