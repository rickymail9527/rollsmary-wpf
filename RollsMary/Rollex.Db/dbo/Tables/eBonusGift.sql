CREATE TABLE [dbo].[eBonusGift] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]       INT             NOT NULL,
    [wCurDateTime]  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]         DATE            NULL,
    [wYearMth]      VARCHAR (6)     NOT NULL,
    [wAgentCodeIn]  VARCHAR (14)    NOT NULL,
    [wType]         VARCHAR (20)    NOT NULL,
    [wChecked]      CHAR (1)        CONSTRAINT [DF_eBonisGift_wChecked] DEFAULT ('N') NOT NULL,
    [wRemark]       NVARCHAR (100)  NOT NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wRollingToday] NUMERIC (22, 4) NULL,
    CONSTRAINT [PK_eBonisGift] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'POINTS/ROOM/AIRTICKET/MONTHROOM', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eBonusGift', @level2type = N'COLUMN', @level2name = N'wType';

