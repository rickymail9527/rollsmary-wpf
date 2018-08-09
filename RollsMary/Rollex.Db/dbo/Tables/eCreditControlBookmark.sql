CREATE TABLE [dbo].[eCreditControlBookmark] (
    [RowID]          BIGINT         NOT NULL,
    [wCompNo]        INT            NOT NULL,
    [wCageCodeIn]    VARCHAR (14)   NOT NULL,
    [wCurDateTime]   DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]          DATE           NOT NULL,
    [wShift]         CHAR (1)       NOT NULL,
    [wPeriodCodeIn]  VARCHAR (14)   NULL,
    [wType]          VARCHAR (5)    NOT NULL,
    [wAgentCodeIn]   VARCHAR (14)   NOT NULL,
    [wRefNo]         VARCHAR (15)   NULL,
    [wBookmarkStaff] BIGINT         NOT NULL,
    [wBookmarkTeam]  CHAR (1)       NOT NULL,
    [wRemark]        NVARCHAR (100) NULL,
    [wActive]        CHAR (1)       DEFAULT ('Y') NOT NULL,
    [wUpdBy]         BIGINT         NOT NULL,
    [wUpdDt]         DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);














GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'AGENT/IOU', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlBookmark', @level2type = N'COLUMN', @level2name = N'wType';

