CREATE TABLE [dbo].[eBonusNotificationLog] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NOT NULL,
    [wCompNo]         INT             NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wYearMth]        VARCHAR (6)     CONSTRAINT [DF__eBonusNot__wYearMth] DEFAULT ('') NULL,
    [wDate]           DATE            NULL,
    [wType]           VARCHAR (50)    NOT NULL,
    [wSoleRollingHKD] NUMERIC (22, 4) NULL,
    [wLineRollingHKD] NUMERIC (22, 4) NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'POINTS,ROOM,AIRTICKET,LONGROOM,POINTS50K,POINTS100K,POINTS150K,POINTS200K,POINTS300K', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eBonusNotificationLog', @level2type = N'COLUMN', @level2name = N'wType';

