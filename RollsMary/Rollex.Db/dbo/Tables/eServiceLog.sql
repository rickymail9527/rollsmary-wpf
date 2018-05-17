CREATE TABLE [dbo].[eServiceLog] (
    [RowID]          BIGINT        IDENTITY (1, 1) NOT NULL,
    [wProcessName]   VARCHAR (50)  NULL,
    [wLocationGrp]   VARCHAR (15)  NULL,
    [wTryRun]        CHAR (1)      NULL,
    [wLineGrp]       NVARCHAR (10) NULL,
    [wYearMth]       VARCHAR (6)   NULL,
    [wStartDateTime] DATETIME2 (7) NULL,
    [wEndDateTime]   DATETIME2 (7) NULL,
    [wUpdBy]         BIGINT        NULL,
    [wAgentCodeIn]   VARCHAR (14)  CONSTRAINT [DF_eServiceLog_wAgentCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_eSettleTranLog] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);








GO
CREATE NONCLUSTERED INDEX [PI_eServiceLog01]
    ON [dbo].[eServiceLog]([wProcessName] ASC, [wAgentCodeIn] ASC, [wLocationGrp] ASC, [wYearMth] ASC, [wTryRun] ASC, [wLineGrp] ASC, [wEndDateTime] ASC)
    ON [PRIMARY];

