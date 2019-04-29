CREATE TABLE [dbo].[eBonusPointsLog] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wBatchNo]     BIGINT          NOT NULL,
    [wYearMth]     VARCHAR (6)     NOT NULL,
    [wCurDateTime] DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wLineGrp]     NVARCHAR (10)   NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wLineRolling] NUMERIC (22, 4) NOT NULL,
    [wPoints]      NUMERIC (18, 4) NOT NULL,
    [wReceive]     NUMERIC (18, 4) NOT NULL,
    [wSubReceive]  NUMERIC (18, 4) NOT NULL,
    [wExpired]     INT             NOT NULL,
    [wUpdBy]       BIGINT          NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wApproveBy]   BIGINT          NULL,
    [wApproveDt]   DATETIME2 (7)   NULL,
    [wStatus]      CHAR (1)        DEFAULT ('N') NOT NULL,
    [wSMSStatus]   CHAR (1)        DEFAULT ('N') NOT NULL,
    [wIsVoid]      CHAR (1)        DEFAULT ('N') NOT NULL,
    [wRemark]      NVARCHAR (400)  NULL,
    [wRealReceive] NUMERIC (18, 4) NULL,
    [wRolling]     NUMERIC (22, 4) NULL,
    CONSTRAINT [PK_eBonusPointsLog] PRIMARY KEY CLUSTERED ([RowID] ASC)
);









