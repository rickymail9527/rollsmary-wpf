CREATE TABLE [dbo].[eCreditControlNotice] (
    [RowID]                 BIGINT          NOT NULL,
    [wCompNo]               INT             NOT NULL,
    [wCageCodeIn]           VARCHAR (14)    NOT NULL,
    [wCurDateTime]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                 DATE            NOT NULL,
    [wShift]                CHAR (1)        NOT NULL,
    [wPeriodCodeIn]         VARCHAR (14)    NULL,
    [wAgentCodeIn]          VARCHAR (14)    NOT NULL,
    [wTitle]                NVARCHAR (1000) DEFAULT ('') NULL,
    [wTelNo]                VARCHAR (200)   NULL,
    [wCreditAmt]            NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCreditDate]           DATE            NOT NULL,
    [wIOUOutstanding]       NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUOutstandingExpire] NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wLastExpireDay]        INT             DEFAULT ((0)) NOT NULL,
    [wPenalty]              NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wResponse]             NVARCHAR (1000) DEFAULT ('') NULL,
    [wSolution]             NVARCHAR (1000) DEFAULT ('') NULL,
    [wCenterRemark]         NVARCHAR (1000) DEFAULT ('') NULL,
    [wCEORemark]            NVARCHAR (1000) DEFAULT ('') NULL,
    [wUpdBy]                BIGINT          NOT NULL,
    [wUpdDt]                DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wLastReturnDate]       DATE            CONSTRAINT [DF_eCreditControlNotice_wLastReturnDate] DEFAULT ('1900-01-01') NOT NULL,
    [wLastReturnAmt]        NUMERIC (18, 4) CONSTRAINT [DF_eCreditControlNotice_wLastReturnAmt] DEFAULT ((0)) NOT NULL,
    [wNotice]               NVARCHAR (MAX)  CONSTRAINT [DF_eCreditControlNotice_wNotice] DEFAULT ('') NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);



