CREATE TABLE [dbo].[eCreditControl] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]         INT             NOT NULL,
    [wCageCodeIn]     VARCHAR (14)    NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wLocation]       VARCHAR (15)    NOT NULL,
    [wTaskName]       NVARCHAR (40)   NULL,
    [wTaskDesc]       NVARCHAR (1000) NULL,
    [wUserLineGrp]    NVARCHAR (10)   NULL,
    [wRemark]         NVARCHAR (1000) NULL,
    [wResponse]       NVARCHAR (20)   NULL,
    [wStatus]         VARCHAR (20)    NOT NULL,
    [wCrtBy]          BIGINT          NOT NULL,
    [wUpdBy]          BIGINT          NULL,
    [wUpdDt]          DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wFollowDate]     DATE            NULL,
    [wDelayCount]     INT             NULL,
    [wRemind]         NVARCHAR (1000) NULL,
    [wPaymentMethod]  NVARCHAR (1000) NULL,
    [wPaymentRemark]  NVARCHAR (1000) NULL,
    [wIOUHistory]     NVARCHAR (1000) NULL,
    [wHoldCommission] CHAR (1)        DEFAULT ('N') NULL,
    [wType]           VARCHAR (30)    NULL,
    CONSTRAINT [PK_eCreditControl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);









