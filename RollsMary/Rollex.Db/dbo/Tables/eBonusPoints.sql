CREATE TABLE [dbo].[eBonusPoints] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wYearMth]      VARCHAR (6)     NOT NULL,
    [wCurDateTime]  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCompNo]       INT             NOT NULL,
    [wLineGrp]      NVARCHAR (10)   NOT NULL,
    [wAgentCodeIn]  VARCHAR (14)    NOT NULL,
    [wLineRolling]  NUMERIC (22, 4) NOT NULL,
    [wPoints]       NUMERIC (18, 4) NOT NULL,
    [wExpired]      INT             NOT NULL,
    [wRemark]       NVARCHAR (400)  NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wSettlePoints] NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_eBonusPoints] PRIMARY KEY CLUSTERED ([RowID] ASC)
);














GO
