CREATE TABLE [dbo].[eMonthlyInterest] (
    [RowID]                  BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]                INT             NOT NULL,
    [wCageCodeIn]            VARCHAR (14)    NOT NULL,
    [wShift]                 CHAR (1)        NOT NULL,
    [wAgentCodeIn]           VARCHAR (14)    NOT NULL,
    [wCapitalTranRid]        BIGINT          NOT NULL,
    [wCustomerRid]           BIGINT          NULL,
    [wRefNo]                 VARCHAR (15)    NOT NULL,
    [wDepositDateTime]       DATETIME2 (7)   NOT NULL,
    [wInterestDate]          DATE            NOT NULL,
    [wCapitalAmount]         NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wCapi__3CA9F2BB] DEFAULT ((0)) NOT NULL,
    [wRate]                  NUMERIC (7, 4)  NULL,
    [wInterestAmount]        NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wInte__3D9E16F4] DEFAULT ((0)) NOT NULL,
    [wTtlPenalty]            NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wTtlP__3E923B2D] DEFAULT ((0)) NOT NULL,
    [wChargePenalty]         NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wChar__3F865F66] DEFAULT ((0)) NOT NULL,
    [wRealPenalty]           NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wReal__407A839F] DEFAULT ((0)) NOT NULL,
    [wRealInterestAmount]    NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wReal__416EA7D8] DEFAULT ((0)) NOT NULL,
    [wConfrimInterestAmount] NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wConf__4262CC11] DEFAULT ((0)) NOT NULL,
    [wConfrimPenalty]        NUMERIC (18, 4) CONSTRAINT [DF__eMonthlyI__wConf__4356F04A] DEFAULT ((0)) NOT NULL,
    [wPeriodCodeIn]          VARCHAR (14)    NULL,
    [wCurDateTime]           DATETIME2 (7)   NOT NULL,
    [wRemark]                NVARCHAR (1000) NULL,
    [wStatus]                CHAR (1)        NOT NULL,
    [wCrtBy]                 BIGINT          NOT NULL,
    [wUpdBy]                 BIGINT          NOT NULL,
    [wUpdDt]                 DATETIME2 (7)   CONSTRAINT [DF__eMonthlyI__wUpdD__6D381B7D] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wPenaltyID]             BIGINT          NULL,
    [wCurrCode]              VARCHAR (3)     NULL,
    [wFxRate]                NUMERIC (12, 6) NULL,
    [wTtlRolling]            NUMERIC (22, 4) NULL,
    [wYearMth]               VARCHAR (6)     NULL,
    [wTtlCapitalAmount]      NUMERIC (18, 4) NULL,
    [wPoint]                 NUMERIC (18, 4) NULL,
    [wIsPartialPoint]        CHAR (1)        CONSTRAINT [DF__eMonthlyI__wIsPa__444B1483] DEFAULT ('N') NOT NULL,
    [wPointID]               BIGINT          NULL,
    [wOrgInterestAmount]     NUMERIC (18, 4) NULL,
    [wConfrimPoint]          NUMERIC (18, 4) NULL,
    [wOrgPoint]              NUMERIC (18, 4) CONSTRAINT [DF_eMonthlyInterest_wOrgPoint] DEFAULT ((0)) NULL,
    [wOrgChargePenalty]      NUMERIC (18, 4) CONSTRAINT [DF_eMonthlyInterest_wOrgChargePenalty] DEFAULT ((0)) NULL,
    [wGuid]                  VARCHAR (30)    NULL,
    CONSTRAINT [eMonthlyInterest_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);



















