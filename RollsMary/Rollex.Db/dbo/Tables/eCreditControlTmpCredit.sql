CREATE TABLE [dbo].[eCreditControlTmpCredit] (
    [RowID]            BIGINT          NOT NULL,
    [wCompNo]          INT             NOT NULL,
    [wCageCodeIn]      VARCHAR (14)    NOT NULL,
    [wCurDateTime]     DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]            DATE            NOT NULL,
    [wShift]           CHAR (1)        NOT NULL,
    [wPeriodCodeIn]    VARCHAR (14)    NOT NULL,
    [wAgentCodeIn]     VARCHAR (14)    NOT NULL,
    [wNoticeDate]      DATE            NULL,
    [wCreditTmpAmt]    NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCreditLimitDate] DATE            NULL,
    [wCreditMarker]    NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wRemark]          NVARCHAR (1000) CONSTRAINT [DF__eCreditCo__wRema__02CA9745] DEFAULT ('') NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);



